import 'dart:convert';

import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/data/local/app_database.dart';
import 'package:medbat/core/utils/json_repair.dart';
import 'package:medbat/core/utils/logger.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_provenance.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_staged_result.dart';
import 'package:medbat/features/records/domain/entity/i_fhir_resource.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_resource.dart';
import 'package:uuid/uuid.dart';

/// Maps structured JSON from an external A2A agent into MedBat mapping resources
/// and/or FHIR resources without persisting anything.
///
/// Two input shapes are supported:
/// 1. MedBat mapping-resource JSON (e.g. `observationName`, `givenName`),
/// 2. raw FHIR R4 JSON (e.g. `code`, `valueQuantity`, `name`).
class A2AFhirMapper {
  const A2AFhirMapper();

  static const Uuid _uuid = Uuid();

  /// Distinctive keys that select the mapping-schema path. Kept narrow so raw
  /// FHIR resources are not mistaken for mapping resources (e.g. both shapes
  /// can contain `gender` or `conclusion`).
  static const Map<String, Set<String>> _mappingDetectors = {
    'Patient': {
      'familyName',
      'givenName',
      'dateOfBirth',
      'patientIdentifier',
      'patientMRN',
      'patientId',
    },
    'Encounter': {'encounterType', 'periodStart'},
    'DiagnosticReport': {'reportName', 'issuedDate'},
    'Observation': {'observationName', 'referenceRange'},
    'Condition': {'conditionName'},
    'AllergyIntolerance': {'substance', 'manifestation'},
    'MedicationStatement': {'medicationName', 'reason'},
    'Organization': {'organizationName', 'phone'},
    'Practitioner': {'practitionerName', 'specialty'},
    'Procedure': {'procedureName', 'reason'},
  };

  static const Map<String, List<String>> _mappingFields = {
    'Patient': [
      'familyName',
      'givenName',
      'dateOfBirth',
      'gender',
      'patientIdentifier',
    ],
    'Encounter': ['encounterType', 'periodStart'],
    'DiagnosticReport': ['reportName', 'conclusion', 'issuedDate'],
    'Observation': ['observationName', 'value', 'unit', 'referenceRange'],
    'Condition': ['conditionName', 'onsetDateTime', 'clinicalStatus'],
    'AllergyIntolerance': ['substance', 'manifestation', 'category'],
    'MedicationStatement': ['medicationName', 'dosage', 'reason'],
    'Organization': ['organizationName', 'address', 'phone'],
    'Practitioner': ['practitionerName', 'specialty', 'identifier'],
    'Procedure': ['procedureName', 'performedDateTime', 'reason'],
  };

  static const Set<String> _supportedRawFhirTypes = {
    'Patient',
    'Observation',
    'Encounter',
    'Condition',
    'AllergyIntolerance',
    'Medication',
    'MedicationRequest',
    'MedicationStatement',
    'MedicationAdministration',
    'MedicationDispense',
    'Procedure',
    'DiagnosticReport',
    'DocumentReference',
    'Immunization',
    'CareTeam',
    'Goal',
    'Location',
    'Organization',
    'Practitioner',
    'PractitionerRole',
    'RelatedPerson',
    'ServiceRequest',
    'Specimen',
    'Binary',
    'Media',
    'AdverseEvent',
    'Claim',
    'ExplanationOfBenefit',
    'Coverage',
  };

  static const Set<String> _rawIgnorableKeys = {
    'resourceType',
    'id',
    'meta',
    'text',
    'language',
    'implicitRules',
    'subject',
    'encounter',
    'status',
  };

  /// Maps [structuredData] (or JSON text) into staged resources bound to
  /// [subjectId], optional [encounterId], and the A2A [provenance].
  A2AMappingResult map(
    Object? structuredData, {
    String? text,
    required A2AProvenance provenance,
    required String subjectId,
    String? encounterId,
  }) {
    if (subjectId.trim().isEmpty) {
      throw const A2AConfigurationError(
        'A2A staging requires a non-empty patient subjectId.',
      );
    }
    if (!provenance.isSafeExternalProvenance) {
      throw const A2AConfigurationError(
        'A2A staging requires an isolated external/A2A '
        'provenance source.',
      );
    }

    final candidates = _resolveCandidates(structuredData, text);
    final issues = <A2AMappingIssue>[];
    final resources = <A2AMappedResource>[];

    if (candidates.isEmpty) {
      issues.add(
        const A2AMappingIssue(
          code: 'no_resources',
          message: 'Structured JSON does not contain any FHIR resources.',
        ),
      );
      return A2AMappingResult(
        resources: resources,
        issues: issues,
      );
    }

    for (var index = 0; index < candidates.length; index++) {
      final candidate = candidates[index];
      final typeValue = candidate['resourceType'];
      if (typeValue is! String || typeValue.trim().isEmpty) {
        issues.add(
          A2AMappingIssue(
            code: 'missing_resource_type',
            message: 'Resource at index $index has no string resourceType.',
            index: index,
          ),
        );
        continue;
      }

      final type = typeValue.trim();
      final outcome = _mapCandidate(
        candidate,
        type: type,
        provenance: provenance,
        subjectId: subjectId,
        encounterId: encounterId,
      );
      final mapped = outcome.resource;
      if (mapped != null) {
        resources.add(mapped);
      } else {
        final reason = outcome.failureReason ?? 'unknown_failure';
        final rawId = candidate['id'];
        final resourceId = type == 'Patient'
            ? null
            : (rawId is String && rawId.trim().isNotEmpty)
                ? rawId.trim()
                : null;
        final issue = A2AMappingIssue(
          code: 'invalid_resource',
          message:
              'Resource at index $index could not be mapped to a valid '
              '$type resource ($reason).',
          resourceType: type,
          resourceId: resourceId,
          index: index,
          reason: reason,
        );
        issues.add(issue);
      }
    }

    return A2AMappingResult(
      resources: resources,
      issues: issues,
    );
  }

  _CandidateOutcome _mapCandidate(
    Map<String, dynamic> candidate, {
    required String type,
    required A2AProvenance provenance,
    required String subjectId,
    String? encounterId,
  }) {
    if (_looksLikeMapping(candidate, type)) {
      final normalized = _normalizeMapping(candidate, type);
      if (normalized != null) {
        try {
          final mapping = MappingResource.fromJson(normalized);
          if (mapping.isValid) {
            final resource = mapping.toFhirResource(
              sourceId: provenance.sourceId,
              subjectId: subjectId,
              encounterId: encounterId,
            );
            return _CandidateOutcome.mapped(
              A2AMappedResource(
                resource: resource,
                mappingResource: mapping,
              ),
            );
          }
        } on Object {
          // Fall through to the raw FHIR mapping below.
        }
      }
      // Detector fields can also appear in raw FHIR (e.g. `referenceRange`),
      // so an invalid mapping-schema interpretation must not reject a valid
      // raw FHIR resource.
    }

    if (!_supportedRawFhirTypes.contains(type)) {
      return const _CandidateOutcome.failed('unsupported_resource_type');
    }
    try {
      final raw = _normalizeRawFhir(candidate, type: type);
      if (!_hasRawContent(raw)) {
        return const _CandidateOutcome.failed('empty_resource');
      }
      final resource = _rawToFhir(
        raw,
        type: type,
        provenance: provenance,
        subjectId: subjectId,
        encounterId: encounterId,
      );
      return _CandidateOutcome.mapped(A2AMappedResource(resource: resource));
    } on Object catch (error) {
      // Never log the raw error text: it may contain PHI from the payload.
      return _CandidateOutcome.failed(
        'fhir_parse_failed:${error.runtimeType}',
      );
    }
  }

  bool _looksLikeMapping(Map<String, dynamic> candidate, String type) {
    final detectors = _mappingDetectors[type];
    if (detectors == null) return false;
    return detectors.any(candidate.containsKey);
  }

  Map<String, dynamic>? _normalizeMapping(
    Map<String, dynamic> raw,
    String type,
  ) {
    final fields = _mappingFields[type];
    if (fields == null) return null;

    final normalized = <String, dynamic>{
      'resourceType': type,
      'id': _ensureId(raw['id']),
    };

    for (final field in fields) {
      if (!raw.containsKey(field)) continue;
      normalized[field] = _normalizeMappedProperty(raw[field]);
    }

    if (type == 'Patient') {
      final label = raw['identifierLabel'];
      if (label is String && label.trim().isNotEmpty) {
        normalized['identifierLabel'] = label.trim();
      }
      if (!normalized.containsKey('patientIdentifier')) {
        final alias = raw['patientMRN'] ?? raw['patientId'];
        if (alias != null) {
          normalized['patientIdentifier'] = _normalizeMappedProperty(alias);
        }
      }
    }

    return normalized;
  }

  Map<String, dynamic> _normalizeMappedProperty(Object? value) {
    if (value is String) {
      final trimmed = value.trim();
      return {
        'value': trimmed,
        'confidenceLevel': trimmed.isEmpty ? 0.0 : 1.0,
      };
    }
    if (value is num || value is bool) {
      return {'value': value.toString(), 'confidenceLevel': 1.0};
    }
    if (value is Map) {
      final rawValue = value['value'];
      final textValue = switch (rawValue) {
        String s => s.trim(),
        null => '',
        _ => rawValue.toString().trim(),
      };
      final rawConfidence = value['confidenceLevel'];
      double confidence;
      if (rawConfidence is num) {
        confidence = rawConfidence.toDouble().clamp(0.0, 1.0).toDouble();
      } else {
        confidence = textValue.isEmpty ? 0.0 : 1.0;
      }
      if (textValue.isEmpty) confidence = 0.0;
      return {'value': textValue, 'confidenceLevel': confidence};
    }
    return const {'value': '', 'confidenceLevel': 0.0};
  }

  Map<String, dynamic> _normalizeRawFhir(
    Map<String, dynamic> raw, {
    required String type,
  }) {
    final normalized = Map<String, dynamic>.from(raw);
    normalized['id'] = _ensureId(raw['id']);
    // External agents sometimes omit the mandatory Observation.status, which
    // makes strict FHIR parsing reject an otherwise valid observation. Default
    // it to `unknown` so qualitative/quantitative results are still staged.
    if (type == 'Observation') {
      final status = normalized['status'];
      if (status is! String || status.trim().isEmpty) {
        normalized['status'] = 'unknown';
      }
    }
    return normalized;
  }

  IFhirResource _rawToFhir(
    Map<String, dynamic> raw, {
    required String type,
    required A2AProvenance provenance,
    required String subjectId,
    String? encounterId,
  }) {
    final id = _ensureId(raw['id']);
    raw['id'] = id;

    final dto = FhirResourceLocalDto(
      id: id,
      sourceId: provenance.sourceId,
      resourceType: type,
      resourceId: id,
      title: type,
      date: _rawDate(raw),
      resourceRaw: jsonEncode(raw),
      encounterId: encounterId,
      subjectId: subjectId,
    );

    return IFhirResource.fromLocalDto(dto);
  }

  bool _hasRawContent(Map<String, dynamic> raw) {
    for (final entry in raw.entries) {
      if (_rawIgnorableKeys.contains(entry.key)) continue;
      final value = entry.value;
      if (value == null) continue;
      if (value is String && value.trim().isEmpty) continue;
      return true;
    }
    return false;
  }

  DateTime? _rawDate(Map<String, dynamic> raw) {
    const dateKeys = [
      'issued',
      'effectiveDateTime',
      'recordedDate',
      'authoredOn',
      'occurrenceDateTime',
      'performedDateTime',
      'date',
    ];
    for (final key in dateKeys) {
      final value = raw[key];
      if (value is String) {
        final parsed = DateTime.tryParse(value);
        if (parsed != null) return parsed;
      }
    }
    final period = raw['period'];
    if (period is Map) {
      final start = period['start'];
      if (start is String) return DateTime.tryParse(start);
    }
    return null;
  }

  static const List<String> _envelopeKeys = [
    'resources',
    'resource',
    'result',
    'data',
    'payload',
    'fhir',
    'bundle',
    'output',
    'response',
  ];

  /// Candidate selection: prefer `structuredData`, but fall back to JSON found
  /// in `text` when the structured payload is missing/partial and the text
  /// yields a typed FHIR payload. Keeps both monolithic (`@ryubyte`) and
  /// streamed/assembled (`@hanphone`) responses mappable.
  List<Map<String, dynamic>> _resolveCandidates(
    Object? structuredData,
    String? text,
  ) {
    final candidates = _extractCandidates(structuredData);
    if (candidates.any(_hasStringResourceType)) return candidates;

    final decoded = _decodeText(text);
    if (decoded == null) return candidates;
    final fromText = _extractCandidates(decoded);
    if (fromText.any(_hasStringResourceType)) {
      logger.d(
        '[ScanA2A] using JSON found in text fallback '
        '(chars=${text?.trim().length ?? 0})',
      );
      return fromText;
    }
    return candidates.isNotEmpty ? candidates : fromText;
  }

  bool _hasStringResourceType(Map<String, dynamic> candidate) {
    final type = candidate['resourceType'];
    return type is String && type.trim().isNotEmpty;
  }

  List<Map<String, dynamic>> _extractCandidates(Object? data) {
    final result = <Map<String, dynamic>>[];
    _collectCandidates(data, result);
    return result;
  }

  void _collectCandidates(Object? value, List<Map<String, dynamic>> out) {
    if (value is List) {
      for (final item in value) {
        _collectCandidates(item, out);
      }
      return;
    }

    if (value is String) {
      // Tolerate double-encoded JSON payloads without throwing.
      final decoded = _decodeText(value);
      if (decoded is Map || decoded is List) {
        _collectCandidates(decoded, out);
      }
      return;
    }

    if (value is! Map) return;

    final Map<String, dynamic> map;
    try {
      map = Map<String, dynamic>.from(value);
    } on Object {
      // Skip maps with non-string keys.
      return;
    }

    final rawType = map['resourceType'];
    final type = rawType is String ? rawType.trim() : '';

    if (type.isNotEmpty) {
      if (type == 'Bundle' && _collectBundleEntries(map, out)) return;
      // A single FHIR/mapping resource. Do not recurse: nested maps belong to
      // the resource itself.
      out.add(map);
      return;
    }

    // No resourceType: unwrap known response envelopes (e.g. `result`, `data`,
    // `payload`, `fhir`, `bundle`, `resources`, `resource`).
    for (final key in _envelopeKeys) {
      final nested = map[key];
      if (nested is Map || nested is List) {
        _collectCandidates(nested, out);
        return;
      }
    }
    for (final key in _envelopeKeys) {
      final nested = map[key];
      if (nested is String) {
        final decoded = _decodeText(nested);
        if (decoded is Map || decoded is List) {
          _collectCandidates(decoded, out);
          return;
        }
      }
    }

    // Bundle-like object without a resourceType key.
    if (_collectBundleEntries(map, out)) return;

    // Unknown wrapper: if FHIR resources are nested anywhere (e.g. keyed
    // patients/observations without an explicit envelope), unwrap them instead
    // of failing the whole response at index 0.
    if (_containsResource(map)) {
      for (final nested in map.values) {
        if (nested is Map || nested is List) {
          _collectCandidates(nested, out);
        }
      }
      return;
    }

    // Keep unsupported objects so staging reports a clear, safe issue.
    out.add(map);
  }

  bool _collectBundleEntries(
    Map<String, dynamic> map,
    List<Map<String, dynamic>> out,
  ) {
    final entries = map['entry'];
    if (entries is! List || entries.isEmpty) return false;
    for (final entry in entries) {
      if (entry is Map && entry['resource'] is Map) {
        _collectCandidates(entry['resource'], out);
      } else {
        _collectCandidates(entry, out);
      }
    }
    return true;
  }

  bool _containsResource(Object? value) {
    if (value is List) {
      for (final item in value) {
        if (_containsResource(item)) return true;
      }
      return false;
    }
    if (value is Map) {
      final type = value['resourceType'];
      if (type is String && type.trim().isNotEmpty) return true;
      for (final nested in value.values) {
        if (nested is Map || nested is List) {
          if (_containsResource(nested)) return true;
        }
      }
    }
    return false;
  }

  Object? _decodeText(String? text) {
    if (text == null || text.trim().isEmpty) return null;
    return tryDecodeLenientJson(text);
  }

  String _ensureId(Object? value) {
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) return trimmed;
    }
    return _uuid.v4();
  }
}

/// Result of mapping a single candidate: either a resource or a PHI-safe
/// failure reason used for `[ScanA2A]` diagnostics.
class _CandidateOutcome {
  const _CandidateOutcome.mapped(A2AMappedResource this.resource)
      : failureReason = null;

  const _CandidateOutcome.failed(String this.failureReason) : resource = null;

  final A2AMappedResource? resource;
  final String? failureReason;
}

/// Output of the mapper before the review repository wraps it as staged data.
class A2AMappingResult {
  const A2AMappingResult({
    required this.resources,
    this.issues = const [],
  });

  final List<A2AMappedResource> resources;
  final List<A2AMappingIssue> issues;

  bool get hasResources => resources.isNotEmpty;
}
