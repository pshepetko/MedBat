import 'package:medbat/features/agent_delegation/domain/a2a_provenance.dart';
import 'package:medbat/features/records/domain/entity/i_fhir_resource.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_resource.dart';

/// A bounded validation issue found while mapping A2A JSON.
class A2AMappingIssue {
  const A2AMappingIssue({
    required this.code,
    required this.message,
    this.resourceType,
    this.resourceId,
    this.index,
    this.reason,
  });

  final String code;
  final String message;
  final String? resourceType;

  /// Non-PHI resource identifier (never a patient id) for diagnostics.
  final String? resourceId;

  final int? index;

  /// Machine-readable, PHI-safe failure reason used for `[ScanA2A]` logs.
  final String? reason;

  @override
  String toString() {
    final suffix = resourceType == null ? '' : ' [$resourceType]';
    final reasonSuffix = reason == null ? '' : ' ($reason)';
    return 'A2AMappingIssue($code)$suffix$reasonSuffix: $message';
  }
}

/// A validated resource ready for the review/preview stage.
class A2AMappedResource {
  const A2AMappedResource({
    required this.resource,
    this.mappingResource,
    this.issues = const [],
  });

  final IFhirResource resource;

  /// Present when the input used MedBat's mapping-resource schema.
  final MappingResource? mappingResource;

  final List<A2AMappingIssue> issues;

  bool get isValid => issues.isEmpty;
}

/// Staged (not yet persisted) output of one A2A delegation.
class A2AStagedResult {
  const A2AStagedResult({
    required this.provenance,
    required this.subjectId,
    this.encounterId,
    required this.resources,
    this.issues = const [],
  });

  final A2AProvenance provenance;
  final String subjectId;
  final String? encounterId;
  final List<A2AMappedResource> resources;

  /// Issues that prevented one or more candidates from being mapped.
  final List<A2AMappingIssue> issues;

  bool get hasErrors =>
      issues.isNotEmpty || resources.any((resource) => !resource.isValid);

  /// Confirmation is only allowed when every staged resource validated.
  bool get canConfirm => resources.isNotEmpty && !hasErrors;

  /// Resources that may be passed to `SyncRepository.saveResources`.
  List<IFhirResource> get persistableResources {
    return List<IFhirResource>.unmodifiable(
      resources.where((resource) => resource.isValid).map((r) => r.resource),
    );
  }
}
