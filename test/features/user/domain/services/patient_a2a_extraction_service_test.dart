import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/a2a/a2a_agent_configuration.dart';
import 'package:medbat/core/di/injection.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_data_source.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_settings_repository.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegator_factory.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_delegation_settings.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_provenance.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_review_repository.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_staged_result.dart';
import 'package:medbat/features/records/domain/entity/i_fhir_resource.dart';
import 'package:medbat/features/user/domain/services/patient_a2a_extraction_service.dart';

class _DisabledSettingsRepository implements A2ADelegationSettingsRepository {
  @override
  Future<A2ADelegationSettings> load() async => const A2ADelegationSettings();

  @override
  Future<void> save(A2ADelegationSettings settings) async {}

  @override
  Future<bool> saveToken(String token) async => false;

  @override
  Future<bool> clearToken() async => false;
}

class _UnusedDelegatorFactory implements A2ADelegatorFactory {
  @override
  A2ADelegationDataSource create({
    required A2AAgentConfiguration configuration,
    required A2APollingPolicy polling,
  }) {
    throw StateError('delegator must not be created when A2A is disabled');
  }
}

class _UnusedReviewRepository implements A2AReviewRepository {
  @override
  A2AStagedResult stage({
    required Object? structuredData,
    String? text,
    required A2AProvenance provenance,
    required String subjectId,
    String? encounterId,
  }) {
    throw StateError('stage must not run when A2A is disabled');
  }

  @override
  Future<List<IFhirResource>> confirm(A2AStagedResult staged) async {
    throw StateError('confirm must not run when A2A is disabled');
  }
}

void main() {
  const service = PatientA2AExtractionService();

  setUp(() async {
    await getIt.reset();
  });

  tearDown(() async {
    await getIt.reset();
  });

  test('returns null for empty recognised text', () async {
    expect(
      await service.extractPatientProfile(documentText: '   '),
      isNull,
    );
  });

  test('returns null when A2A services are not registered', () async {
    expect(
      await service.extractPatientProfile(
        documentText: 'Given Name: test',
      ),
      isNull,
    );
  });

  test('returns null when A2A settings are disabled', () async {
    getIt.registerSingleton<A2ADelegationSettingsRepository>(
      _DisabledSettingsRepository(),
    );
    getIt.registerSingleton<A2ADelegatorFactory>(_UnusedDelegatorFactory());
    getIt.registerSingleton<A2AReviewRepository>(_UnusedReviewRepository());

    expect(
      await service.extractPatientProfile(
        documentText: 'Given Name: test',
      ),
      isNull,
    );
  });
}
