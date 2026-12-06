import 'package:fhir_r4/fhir_r4.dart' as fhir_r4;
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

    for (final mapped in staged.resources) {
      final mappingResource = mapped.mappingResource;
      if (mappingResource != null) {
        if (mappingResource is MappingPatient) {
          patient ??= mappingResource;
        } else if (mappingResource is MappingEncounter) {
          encounter ??= mappingResource;
        } else if (mappingResource is MappingObservation) {
          resources.add(mappingResource);
        }
        continue;
      }

      final resource = mapped.resource;
      if (resource is Patient) {
        patient ??= MappingPatient.fromFhirResource(resource);
      } else if (resource is Encounter) {
        encounter ??= MappingEncounter.fromFhirResource(resource);
      } else if (resource is Observation) {
        final observation = _toObservation(resource);
        if (observation != null) resources.add(observation);
      }
    }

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

  MappingObservation? _toObservation(Observation observation) {
    final name = (FhirFieldExtractor.extractCodeableConceptText(
                  observation.code,
                ) ??
                observation.displayTitle)
            .trim();
    final range = _referenceRange(observation);
    final id = observation.id.isNotEmpty ? observation.id : _uuid.v4();

    // Blood-pressure panels (e.g. LOINC 85354-9) carry the readings on
    // `component` (systolic/diastolic) without a root `valueQuantity`, so map
    // them into the standard "126/80 mmHg" observation card.
    final bloodPressure =
        FhirObservationExtractor.extractBloodPressureComponents(
      observation.component,
    );
    if (bloodPressure != null) {
      final value =
          '${_formatNumber(bloodPressure.systolic)}/${_formatNumber(bloodPressure.diastolic)}';
      final unit = bloodPressure.unit.trim();
      return MappingObservation(
        id: id,
        observationName: MappedProperty(
          value: name.isEmpty ? 'Blood Pressure' : name,
          confidenceLevel: name.isEmpty ? 0 : 1,
        ),
        value: MappedProperty(value: value, confidenceLevel: 1),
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

    final quantity = observation.valueX?.isAs<fhir_r4.Quantity>();
    final numericValue = quantity?.value?.valueDouble;
    final value = numericValue != null
        ? _formatNumber(numericValue)
        : (FhirFieldExtractor.extractObservationValue(observation.valueX) ?? '')
            .trim();
    final unit = (quantity?.unit?.valueString ?? '').trim();

    if (name.isEmpty && value.isEmpty && range.isEmpty) return null;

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

  String _referenceRange(Observation observation) {
    final ranges = observation.referenceRange;
    if (ranges == null || ranges.isEmpty) return '';
    final range = ranges.first;

    final text = range.text?.valueString;
    if (text != null && text.trim().isNotEmpty) return text.trim();

    final low = range.low?.value?.valueDouble;
    final high = range.high?.value?.valueDouble;
    final unit = range.low?.unit?.valueString ??
        range.high?.unit?.valueString ??
        '';
    final suffix = unit.trim().isEmpty ? '' : ' ${unit.trim()}';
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
