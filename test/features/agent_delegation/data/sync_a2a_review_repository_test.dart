import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/a2a/a2a_delegation_state.dart';
import 'package:medbat/features/agent_delegation/data/a2a_task_result.dart';
import 'package:medbat/features/agent_delegation/data/sync_a2a_review_repository.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_provenance.dart';
import 'package:medbat/features/records/domain/entity/i_fhir_resource.dart';
import 'package:medbat/features/sync/domain/entities/source.dart';
import 'package:medbat/features/sync/domain/entities/sync_qr_data.dart';
import 'package:medbat/features/sync/domain/repository/sync_repository.dart';

class _FakeSyncRepository implements SyncRepository {
  final List<List<IFhirResource>> savedResources = [];
  final List<List<Source>> cachedSources = [];

  @override
  Future<void> saveResources(List<IFhirResource> resources) async {
    savedResources.add(resources);
  }

  @override
  Future<void> cacheSources(List<Source> sources) async {
    cachedSources.add(sources);
  }

  @override
  Future<List<Source>> getSources() async => const [];

  @override
  Future<void> syncResources({required String endpoint}) async {}

  @override
  Future<String?> getLastSyncTimestamp() async => null;

  @override
  void setBaseUrl(String baseUrl) {}

  @override
  void setBearerToken(String token) {}

  @override
  Future<void> saveSyncQrData(SyncQrData qrData) async {}

  @override
  Future<SyncQrData?> getCurrentSyncQrData() async => null;

  @override
  Future<void> updateSourceLabel(String sourceId, String newLabel) async {}

  @override
  Future<void> createWalletSource() async {}

  @override
  Future<void> createDemoDataSource() async {}

  @override
  Future<void> deleteSource(String sourceId) async {}
}

const _validObservation = {
  'resourceType': 'Observation',
  'observationName': 'Heart Rate',
  'value': '72',
  'unit': 'bpm',
};

const _provenance = A2AProvenance();

void main() {
  test('stage is side-effect free and confirm persists only after call',
      () async {
    final syncRepository = _FakeSyncRepository();
    final repository = SyncA2AReviewRepository(syncRepository);

    final staged = repository.stage(
      structuredData: _validObservation,
      provenance: _provenance,
      subjectId: 'patient-1',
      encounterId: 'enc-1',
    );

    expect(staged.canConfirm, isTrue);
    expect(staged.persistableResources, hasLength(1));
    expect(syncRepository.savedResources, isEmpty);
    expect(syncRepository.cachedSources, isEmpty);

    final saved = await repository.confirm(staged);

    expect(saved, hasLength(1));
    expect(syncRepository.savedResources, hasLength(1));
    expect(syncRepository.savedResources.single, saved);

    final source = syncRepository.cachedSources.single.single;
    expect(source.id, A2AProvenance.defaultSourceId);
    expect(source.platformType, 'a2a');
    expect(source.labelSource, A2AProvenance.defaultLabel);

    final resource = saved.single;
    expect(resource.sourceId, A2AProvenance.defaultSourceId);
    expect(resource.subjectId, 'patient-1');
    expect(resource.encounterId, 'enc-1');
  });

  test('confirm refuses an invalid staged result and writes nothing', () async {
    final syncRepository = _FakeSyncRepository();
    final repository = SyncA2AReviewRepository(syncRepository);

    final staged = repository.stage(
      structuredData: {'resourceType': 'Observation'},
      provenance: _provenance,
      subjectId: 'patient-1',
    );

    expect(staged.canConfirm, isFalse);

    await expectLater(
      repository.confirm(staged),
      throwsA(isA<A2AConfigurationError>()),
    );
    expect(syncRepository.savedResources, isEmpty);
    expect(syncRepository.cachedSources, isEmpty);
  });

  test('stage rejects a non-isolated wallet provenance', () {
    final repository = SyncA2AReviewRepository(
      _FakeSyncRepository(),
    );

    expect(
      () => repository.stage(
        structuredData: _validObservation,
        provenance: const A2AProvenance(
          sourceId: 'wallet-patient-1',
          platformType: 'wallet',
        ),
        subjectId: 'patient-1',
      ),
      throwsA(isA<A2AConfigurationError>()),
    );
  });

  test('stageResult adapts a A2ATaskResult', () async {
    final syncRepository = _FakeSyncRepository();
    final repository = SyncA2AReviewRepository(syncRepository);

    const result = A2ATaskResult(
      state: A2ADelegationState.completed,
      structuredData: _validObservation,
    );

    final staged = repository.stageResult(
      result,
      provenance: _provenance,
      subjectId: 'patient-1',
    );

    expect(staged.canConfirm, isTrue);
    expect(syncRepository.savedResources, isEmpty);

    await repository.confirm(staged);
    expect(syncRepository.savedResources, hasLength(1));
  });
}
