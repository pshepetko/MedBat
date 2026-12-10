import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/utils/logger.dart';
import 'package:medbat/features/agent_delegation/data/a2a_task_result.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_fhir_mapper.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_provenance.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_review_repository.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_staged_result.dart';
import 'package:medbat/features/records/domain/entity/i_fhir_resource.dart';
import 'package:medbat/features/sync/domain/repository/sync_repository.dart';

/// Review repository backed by the application [SyncRepository].
///
/// `stage` is side-effect free. `confirm` is the only method that writes to
/// the database, and it first registers the isolated A2A provenance source.
class SyncA2AReviewRepository
    implements A2AReviewRepository {
  SyncA2AReviewRepository(
    this._syncRepository, {
    A2AFhirMapper mapper = const A2AFhirMapper(),
  }) : _mapper = mapper;

  final SyncRepository _syncRepository;
  final A2AFhirMapper _mapper;

  @override
  A2AStagedResult stage({
    required Object? structuredData,
    String? text,
    required A2AProvenance provenance,
    required String subjectId,
    String? encounterId,
  }) {
    final structuredType = structuredData?.runtimeType.toString() ?? 'null';
    final textLength = text?.trim().length ?? 0;
    logger.d(
      '[ScanA2A] staging input: structuredType=$structuredType, '
      'textChars=$textLength, '
      'subjectIdPresent=${subjectId.trim().isNotEmpty}, '
      'encounterIdPresent=${encounterId?.isNotEmpty ?? false}',
    );

    final mapped = _mapper.map(
      structuredData,
      text: text,
      provenance: provenance,
      subjectId: subjectId,
      encounterId: encounterId,
    );

    for (final issue in mapped.issues) {
      logger.w(
        '[ScanA2A] staging issue: type=${issue.resourceType ?? 'unknown'} '
        'id=${issue.resourceId ?? '-'} index=${issue.index ?? '-'} '
        'code=${issue.code} reason=${issue.reason ?? issue.message}',
      );
    }

    logger.d(
      '[ScanA2A] staging output: resources=${mapped.resources.length}, '
      'issues=${mapped.issues.length}',
    );

    return A2AStagedResult(
      provenance: provenance,
      subjectId: subjectId,
      encounterId: encounterId,
      resources: mapped.resources,
      issues: mapped.issues,
    );
  }

  /// Convenience adapter for a `A2ATaskResult` from the data layer.
  A2AStagedResult stageResult(
    A2ATaskResult result, {
    required A2AProvenance provenance,
    required String subjectId,
    String? encounterId,
  }) {
    return stage(
      structuredData: result.structuredData,
      text: result.text,
      provenance: provenance,
      subjectId: subjectId,
      encounterId: encounterId,
    );
  }

  @override
  Future<List<IFhirResource>> confirm(
    A2AStagedResult staged,
  ) async {
    if (!staged.provenance.isSafeExternalProvenance) {
      throw const A2AConfigurationError(
        'A2A confirmation requires an isolated external/A2A '
        'provenance source.',
      );
    }
    if (!staged.canConfirm) {
      throw const A2AConfigurationError(
        'A2A staged result cannot be confirmed because '
        'validation issues remain.',
      );
    }

    await _syncRepository.cacheSources([staged.provenance.toSource()]);
    final resources = staged.persistableResources;
    await _syncRepository.saveResources(resources);
    return resources;
  }
}
