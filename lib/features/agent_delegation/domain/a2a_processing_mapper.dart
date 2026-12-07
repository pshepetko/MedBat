import 'package:fhir_r4/fhir_r4.dart' as fhir_r4;
import 'package:medbat/core/utils/logger.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_staged_result.dart';
import 'package:medbat/features/records/domain/entity/entity.dart';
import 'package:medbat/features/records/domain/utils/fhir_field_extractor.dart';
import 'package:medbat/features/records/domain/utils/extractors/fhir_observation_extractor.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapped_property.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_encounter.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_observation.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_patient.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_resource.dart';
import 'package:uuid/uuid.dart';

/// Result of adapting an A2A response to the standard "Processing" screen.
class A2AProcessingMapping {
  const A2AProcessingMapping({
    required this.patient,
    required this.encounter,
    required this.resources,
  });

  final MappingPatient patient;
  final MappingEncounter encounter;

  /// Editable observations (and other supported resources) for the standard
  /// processing cards.
  final List<MappingResource> resources;
}

/// Converts a staged A2A response into the same mapping models used by the
/// local/cloud extraction flow, so the existing "Processing" screen can render
/// and edit them before the user presses "Done".
///
/// Only Patient and Observation are required by the scanning prompt; an
/// Encounter is reused when the agent returns one and otherwise a minimal
/// editable draft is produced so the standard save flow keeps working.
class A2AProcessingMapper {
  const A2AProcessingMapper();

  static const Uuid _uuid = Uuid();

  A2AProcessingMapping? map(
    A2AStagedResult staged, {
    required String fallbackEncounterLabel,
  }) {
    MappingPatient? patient;
    MappingEncounter? encounter;
    final resources = <MappingResource>[];
    final skipped = <String>[];
    var observationCount = 0;

    for (final mapped in staged.resources) {
      final mappingResource = mapped.mappingResource;
      if (mappingResource != null) {
        if (mappingResource is MappingPatient) {
          patient ??= mappingResource;
        } else if (mappingResource is MappingEncounter) {
          encounter ??= mappingResource;
        } else if (mappingResource is MappingObservation) {
          resources.add(mappingResource);
          observationCount++;
        } else {
          skipped.add('${mapped.resource.fhirType.name}:unsupported_mapping');
        }
        continue;
      }

      final resource = mapped.resource;
      if (resource is Patient) {
        patient ??= MappingPatient.fromFhirResource(resource);
      } else if (resource is Encounter) {
        encounter ??= MappingEncounter.fromFhirResource(resource);
      } else if (resource is Observation) {
        observationCount++;
        final observations = _toObservations(resource);
        if (observations.isEmpty) {
          skipped.add('Observation:${_observationSkipReason(resource)}');
        } else {
          resources.addAll(observations);
        }
      } else {
        skipped.add('${resource.fhirType.name}:unsupported_type');
      }
    }

    logger.d(
      '[ScanA2A] card mapping: staged=${staged.resources.length}, '
      'observations=$observationCount, patient=${patient != null}, '
      'encounter=${encounter != null}, cards=${resources.length}, '
      'skipped=${skipped.length}'
      '${skipped.isEmpty ? '' : ' [${skipped.join(', ')}]'}',
    );

    // A document may contain only demographics (no observations). The patient
    // card is still useful and the user can add resources manually, so require
    // a mapped patient and allow an empty observation list.
    if (patient == null) return null;

    return A2AProcessingMapping(
      patient: patient,
      encounter: encounter ?? _fallbackEncounter(fallbackEncounterLabel),
      resources: List<MappingResource>.unmodifiable(resources),
    );
  }

  /// Converts one FHIR [Observation] into one or more processing cards.
  ///
  /// Blood-pressure panels are combined into a single `sys/dia` card. Other
  /// resource panels without a root value are expanded so each component (e.g.
  /// the four thyroid hormones returned as one Observation) becomes its own
  /// editable observation card.
  List<MappingObservation> _toObservations(Observation observation) {
    final name = (FhirFieldExtractor.extractCodeableConceptText(
                  observation.code,
                ) ??
                observation.displayTitle)
            .trim();
    final range = _referenceRange(observation.referenceRange);
    final id = observation.id.isNotEmpty ? observation.id : _uuid.v4();

    // Blood-pressure panels (e.g. LOINC 85354-9) carry the readings on
    // `component` (systolic/diastolic) without a root `valueQuantity`.
    final bloodPressure =
        FhirObservationExtractor.extractBloodPressureComponents(
      observation.component,
    );
    if (bloodPressure != null) {
      final value =
          '${_formatNumber(bloodPressure.systolic)}/${_formatNumber(bloodPressure.diastolic)}';
      return [
        _buildObservation(
          id: id,
          name: name.isEmpty ? 'Blood Pressure' : name,
          value: value,
          unit: bloodPressure.unit,
          range: range,
        ),
      ];
    }

    // A root value means this is a single measurement; components (if any)
    // only qualify it, so keep one card and avoid duplicating data.
    final hasRootValue = observation.valueX != null;
    if (!hasRootValue && observation.component != null &&
        observation.component!.isNotEmpty) {
      final componentCards = <MappingObservation>[];
      for (final component in observation.component!) {
        final card = _componentToObservation(component);
        if (card != null) componentCards.add(card);
      }
      if (componentCards.isNotEmpty) return componentCards;
    }

    final single = _mapSingleObservation(
      id: id,
      name: name,
      valueX: observation.valueX,
      range: range,
    );
    return single == null ? const [] : [single];
  }

  MappingObservation? _componentToObservation(
    fhir_r4.ObservationComponent component,
  ) {
    final name = (FhirFieldExtractor.extractCodeableConceptText(component.code) ??
            '')
        .trim();
    final value = _readValue(component.valueX);
    final range = _referenceRange(component.referenceRange);

    if (name.isEmpty && value.$1.isEmpty && range.isEmpty) return null;

    return _buildObservation(
      id: _uuid.v4(),
      name: name,
      value: value.$1,
      unit: value.$2,
      range: range,
    );
  }

  MappingObservation? _mapSingleObservation({
    required String id,
    required String name,
    required fhir_r4.ValueXObservation? valueX,
    required String range,
  }) {
    final value = _readValue(valueX);
    if (name.isEmpty && value.$1.isEmpty && range.isEmpty) return null;
    return _buildObservation(
      id: id,
      name: name,
      value: value.$1,
      unit: value.$2,
      range: range,
    );
  }

  MappingObservation _buildObservation({
    required String id,
    required String name,
    required String value,
    required String unit,
    required String range,
  }) {
    return MappingObservation(
      id: id,
      observationName: MappedProperty(
        value: name,
        confidenceLevel: name.isEmpty ? 0 : 1,
      ),
      value: MappedProperty(
        value: value,
        confidenceLevel: value.isEmpty ? 0 : 1,
      ),
      unit: MappedProperty(
        value: unit,
        confidenceLevel: unit.isEmpty ? 0 : 1,
      ),
      referenceRange: MappedProperty(
        value: range,
        confidenceLevel: range.isEmpty ? 0 : 1,
      ),
    );
  }

  /// Reads a value from either a root `valueX` or a component `valueX`.
  ///
  /// Returns the display value plus unit. Preserves qualitative strings
  /// (`valueString` / `valueCodeableConcept`), quantitative comparators
  /// (`< 15`, `> 3`) and arbitrary unit strings (`МО/мл`, `10^3`).
  (String, String) _readValue(dynamic valueX) {
    final quantity = valueX?.isAs<fhir_r4.Quantity>();
    if (quantity != null) {
      final numeric = quantity.value?.valueDouble;
      final comparator = (quantity.comparator?.toString() ?? '').trim();
      final formatted = numeric != null ? _formatNumber(numeric) : '';
      final value = formatted.isEmpty
          ? comparator
          : (comparator.isEmpty ? formatted : '$comparator $formatted');
      final unit = _firstNonEmpty([
        quantity.unit?.valueString,
        quantity.code?.toString(),
      ]);
      return (value, unit);
    }

    final raw =
        (FhirFieldExtractor.extractObservationValue(valueX) ?? '').trim();
    return (raw, '');
  }

  static String _firstNonEmpty(List<String?> values) {
    for (final value in values) {
      final trimmed = value?.trim() ?? '';
      if (trimmed.isNotEmpty) return trimmed;
    }
    return '';
  }

  String _observationSkipReason(Observation observation) {
    if (observation.valueX == null &&
        (observation.component == null || observation.component!.isEmpty)) {
      return 'no_value_or_components';
    }
    return 'no_mappable_fields';
  }

  String _referenceRange(
    List<fhir_r4.ObservationReferenceRange>? ranges,
  ) {
    if (ranges == null || ranges.isEmpty) return '';
    final range = ranges.first;

    final text = range.text?.valueString;
    if (text != null && text.trim().isNotEmpty) return text.trim();

    final low = range.low?.value?.valueDouble;
    final high = range.high?.value?.valueDouble;
    final unit = _firstNonEmpty([
      range.low?.unit?.valueString,
      range.low?.code?.toString(),
      range.high?.unit?.valueString,
      range.high?.code?.toString(),
    ]);
    final suffix = unit.isEmpty ? '' : ' $unit';
    final lowText = low != null ? _formatNumber(low) : null;
    final highText = high != null ? _formatNumber(high) : null;

    if (lowText != null && highText != null) {
      return '$lowText - $highText$suffix';
    }
    if (lowText != null) return '> $lowText$suffix';
    if (highText != null) return '< $highText$suffix';
    return '';
  }

  MappingEncounter _fallbackEncounter(String label) {
    return MappingEncounter(
      id: _uuid.v4(),
      encounterType: MappedProperty(
        value: label,
        confidenceLevel: label.trim().isEmpty ? 0 : 1,
      ),
      periodStart: MappedProperty(
        value: _today(),
        confidenceLevel: 1,
      ),
    );
  }

  static String _today() {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year.toString().padLeft(4, '0')}-$month-$day';
  }

  static String _formatNumber(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toString();
  }
}
