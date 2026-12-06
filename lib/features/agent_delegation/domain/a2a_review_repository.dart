import 'package:medbat/features/agent_delegation/domain/a2a_provenance.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_staged_result.dart';
import 'package:medbat/features/records/domain/entity/i_fhir_resource.dart';

/// Prepares an A2A result for review and persists it only on explicit
/// confirmation.
abstract interface class A2AReviewRepository {
  /// Maps and validates structured A2A data. Must not persist anything.
  A2AStagedResult stage({
    required Object? structuredData,
    String? text,
    required A2AProvenance provenance,
    required String subjectId,
    String? encounterId,
  });

  /// Persists the staged resources through `SyncRepository.saveResources`.
  ///
  /// Callers must invoke this only after the user explicitly confirms. It
  /// throws when the staged result still has validation issues.
  Future<List<IFhirResource>> confirm(A2AStagedResult staged);
}
