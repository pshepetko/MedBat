import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/a2a/a2a_agent_configuration.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/a2a/a2a_delegation_state.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_settings_repository.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_data_source.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegator_factory.dart';
import 'package:medbat/features/agent_delegation/data/a2a_task_result.dart';
import 'package:medbat/features/agent_delegation/data/sync_a2a_review_repository.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_delegation_settings.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_provenance.dart';
import 'package:medbat/features/agent_delegation/presentation/bloc/a2a_delegation_bloc.dart';
import 'package:medbat/features/agent_delegation/presentation/bloc/a2a_delegation_event.dart';
import 'package:medbat/features/agent_delegation/presentation/bloc/a2a_delegation_ui_state.dart';
import 'package:medbat/features/records/domain/entity/i_fhir_resource.dart';
import 'package:medbat/features/sync/domain/entities/source.dart';
import 'package:medbat/features/sync/domain/entities/sync_qr_data.dart';
import 'package:medbat/features/sync/domain/repository/sync_repository.dart';
import 'package:medbat/core/a2a/a2a_protocol.dart' as a2a;

const _observationJson = {
  'resourceType': 'Observation',
  'observationName': 'Heart Rate',
  'value': '72',
  'unit': 'bpm',
};

class _NoopTransport implements a2a.A2ATransport {
  @override
  Future<a2a.JsonRpcResponse> send(a2a.JsonRpcRequest request) async {
    throw UnimplementedError('Transport must not be used in BLoC tests');
  }
}

class _NoopClient extends a2a.A2AClient {
  _NoopClient() : super(transport: _NoopTransport());
}

typedef _DelegateFn = Future<A2ATaskResult> Function(
  String prompt,
  void Function(a2a.Task task)? onTask,
);

class _FakeDelegator extends A2ADelegationDataSource {
  _FakeDelegator({this.delegateFn, this.cancelFn}) : super(client: _NoopClient());

  final _DelegateFn? delegateFn;
  final Future<a2a.Task> Function(String taskId)? cancelFn;

  int delegateCalls = 0;
  int cancelCalls = 0;

  @override
  Future<A2ATaskResult> delegate({
    required String prompt,
    String? contextId,
    String? taskId,
    Map<String, dynamic>? metadata,
    void Function(a2a.Task task)? onTask,
  }) {
    delegateCalls++;
    final fn = delegateFn;
    if (fn == null) throw StateError('No delegate handler configured');
    return fn(prompt, onTask);
  }

  @override
  Future<a2a.Task> cancelTask(String taskId) {
    cancelCalls++;
    final fn = cancelFn;
    if (fn == null) {
      return Future<a2a.Task>.value(
        _task(taskId, a2a.TaskState.canceled),
      );
    }
    return fn(taskId);
  }
}

class _FakeDelegatorFactory implements A2ADelegatorFactory {
  _FakeDelegatorFactory(this.delegator);

  final A2ADelegationDataSource delegator;
  int createCalls = 0;
  A2AAgentConfiguration? lastConfiguration;

  @override
  A2ADelegationDataSource create({
    required A2AAgentConfiguration configuration,
    required A2APollingPolicy polling,
  }) {
    createCalls++;
    lastConfiguration = configuration;
    return delegator;
  }
}

class _FakeSettingsRepository implements A2ADelegationSettingsRepository {
  _FakeSettingsRepository(this.settings);

  A2ADelegationSettings settings;
  int loadCalls = 0;

  @override
  Future<A2ADelegationSettings> load() async {
    loadCalls++;
    return settings;
  }

  @override
  Future<void> save(A2ADelegationSettings settings) async {
    this.settings = settings;
  }

  @override
  Future<bool> saveToken(String token) async => true;

  @override
  Future<bool> clearToken() async => true;
}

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

a2a.Task _task(String id, a2a.TaskState state) {
  return a2a.Task(
    id: id,
    contextId: 'ctx-1',
    status: a2a.TaskStatus(state: state),
  );
}

A2ATaskResult _completedResult() {
  return const A2ATaskResult(
    state: A2ADelegationState.completed,
    taskId: 'task-1',
    contextId: 'ctx-1',
    structuredData: _observationJson,
  );
}

A2ADelegationSettings _settings({
  bool enabled = true,
  bool consent = true,
  bool tokenConfigured = false,
}) {
  return A2ADelegationSettings(
    enabled: enabled,
    consentGiven: consent,
    endpoint: Uri.parse('https://agent.example.com/a2a'),
    timeout: const Duration(seconds: 10),
    tokenConfigured: tokenConfigured,
  );
}

({
  A2ADelegationBloc bloc,
  _FakeSettingsRepository settingsRepository,
  _FakeDelegatorFactory factory,
  _FakeDelegator delegator,
  _FakeSyncRepository syncRepository,
}) _setup({
  A2ADelegationSettings? settings,
  _DelegateFn? delegateFn,
  Future<a2a.Task> Function(String taskId)? cancelFn,
}) {
  final delegator = _FakeDelegator(
    delegateFn: delegateFn,
    cancelFn: cancelFn,
  );
  final factory = _FakeDelegatorFactory(delegator);
  final syncRepository = _FakeSyncRepository();
  final settingsRepository = _FakeSettingsRepository(
    settings ?? _settings(),
  );
  final bloc = A2ADelegationBloc(
    settingsRepository,
    factory,
    SyncA2AReviewRepository(syncRepository),
    const A2APollingPolicy(
      maxAttempts: 3,
      interval: Duration.zero,
      deadline: Duration(seconds: 5),
    ),
  );
  addTearDown(bloc.close);
  return (
    bloc: bloc,
    settingsRepository: settingsRepository,
    factory: factory,
    delegator: delegator,
    syncRepository: syncRepository,
  );
}

Future<List<A2ADelegationUiState>> _collectUntil(
  A2ADelegationBloc bloc,
  bool Function(A2ADelegationUiState state) done,
  void Function() act,
) async {
  final states = <A2ADelegationUiState>[];
  final subscription = bloc.stream.listen(states.add);
  final doneFuture = bloc.stream.firstWhere(done);
  act();
  await doneFuture.timeout(const Duration(seconds: 3));
  await Future<void>.delayed(Duration.zero);
  await subscription.cancel();
  return states;
}

void main() {
  test('initial state is idle', () {
    final env = _setup(settings: _settings(enabled: false, consent: false));
    expect(env.bloc.state.status, A2ADelegationStatus.idle);
  });

  test('refuses to delegate when A2A is disabled', () async {
    final env = _setup(
      settings: _settings(enabled: false),
      delegateFn: (_, __) async => _completedResult(),
    );

    final states = await _collectUntil(
      env.bloc,
      (state) => state.status == A2ADelegationStatus.failed,
      () => env.bloc.add(
        const A2ADelegationStarted(
          prompt: 'do it',
          subjectId: 'patient-1',
        ),
      ),
    );

    expect(
      states.map((state) => state.status),
      [A2ADelegationStatus.submitting, A2ADelegationStatus.failed],
    );
    expect(env.bloc.state.message?.toLowerCase(), contains('disabled'));
    expect(env.factory.createCalls, 0);
    expect(env.delegator.delegateCalls, 0);
    expect(env.syncRepository.savedResources, isEmpty);
  });

  test('refuses to delegate without explicit A2A consent', () async {
    final env = _setup(
      settings: _settings(consent: false),
      delegateFn: (_, __) async => _completedResult(),
    );

    await _collectUntil(
      env.bloc,
      (state) => state.status == A2ADelegationStatus.failed,
      () => env.bloc.add(
        const A2ADelegationStarted(
          prompt: 'do it',
          subjectId: 'patient-1',
        ),
      ),
    );

    expect(env.bloc.state.message?.toLowerCase(), contains('consent'));
    expect(env.factory.createCalls, 0);
    expect(env.delegator.delegateCalls, 0);
    expect(env.syncRepository.savedResources, isEmpty);
  });

  test('runs submitting → polling → completed and saves only on confirm',
      () async {
    final env = _setup(
      delegateFn: (_, onTask) async {
        onTask?.call(_task('task-1', a2a.TaskState.working));
        return _completedResult();
      },
    );

    final states = await _collectUntil(
      env.bloc,
      (state) => state.status == A2ADelegationStatus.completed,
      () => env.bloc.add(
        const A2ADelegationStarted(
          prompt: 'read the record',
          subjectId: 'patient-1',
          encounterId: 'enc-1',
        ),
      ),
    );

    expect(
      states.map((state) => state.status),
      containsAllInOrder([
        A2ADelegationStatus.submitting,
        A2ADelegationStatus.polling,
        A2ADelegationStatus.completed,
      ]),
    );
    expect(env.bloc.state.staged, isNotNull);
    expect(env.bloc.state.canConfirm, isTrue);
    expect(env.syncRepository.savedResources, isEmpty);
    expect(env.syncRepository.cachedSources, isEmpty);

    final config = env.factory.lastConfiguration;
    expect(config, isNotNull);
    expect(config?.endpoint.toString(), 'https://agent.example.com/a2a');
    expect(config?.timeout, const Duration(seconds: 10));
    expect(config?.auth, isA<A2ANoAuth>());

    await _collectUntil(
      env.bloc,
      (state) => state.isConfirmed,
      () => env.bloc.add(const A2ADelegationConfirmed()),
    );

    expect(env.syncRepository.cachedSources, hasLength(1));
    expect(
      env.syncRepository.cachedSources.single.single.id,
      A2AProvenance.defaultSourceId,
    );
    expect(
      env.syncRepository.cachedSources.single.single.platformType,
      'a2a',
    );
    expect(env.syncRepository.savedResources, hasLength(1));
    final saved = env.syncRepository.savedResources.single.single;
    expect(saved.sourceId, A2AProvenance.defaultSourceId);
    expect(saved.subjectId, 'patient-1');
    expect(saved.encounterId, 'enc-1');
    expect(env.bloc.state.isConfirmed, isTrue);
  });

  test('uses bearer auth configuration when a token is configured', () async {
    final env = _setup(
      settings: _settings(tokenConfigured: true),
      delegateFn: (_, __) async => _completedResult(),
    );

    await _collectUntil(
      env.bloc,
      (state) => state.status == A2ADelegationStatus.completed,
      () => env.bloc.add(
        const A2ADelegationStarted(
          prompt: 'do it',
          subjectId: 'patient-1',
        ),
      ),
    );

    expect(env.factory.lastConfiguration?.auth, isA<A2ABearerTokenAuth>());
  });

  test('maps inputRequired without polling', () async {
    final env = _setup(
      delegateFn: (_, __) async => const A2ATaskResult(
        state: A2ADelegationState.inputRequired,
        taskId: 'task-1',
        text: 'Which encounter should I use?',
      ),
    );

    final states = await _collectUntil(
      env.bloc,
      (state) => state.status == A2ADelegationStatus.inputRequired,
      () => env.bloc.add(
        const A2ADelegationStarted(
          prompt: 'do it',
          subjectId: 'patient-1',
        ),
      ),
    );

    expect(
      states.map((state) => state.status),
      [A2ADelegationStatus.submitting, A2ADelegationStatus.inputRequired],
    );
    expect(env.bloc.state.agentMessage, 'Which encounter should I use?');
  });

  test('maps polling limit/deadline failures to failed', () async {
    final env = _setup(
      delegateFn: (_, __) async => throw const A2ATransportError(
        'A2A task polling limit reached (3 attempts).',
        kind: A2ATransportFailureKind.timeout,
      ),
    );

    await _collectUntil(
      env.bloc,
      (state) => state.status == A2ADelegationStatus.failed,
      () => env.bloc.add(
        const A2ADelegationStarted(
          prompt: 'do it',
          subjectId: 'patient-1',
        ),
      ),
    );

    expect(env.bloc.state.message, contains('limit'));
    expect(env.syncRepository.savedResources, isEmpty);
  });

  test('masks secrets and PHI in failure messages', () async {
    final env = _setup(
      delegateFn: (_, __) async => throw const A2ATransportError(
        'email a@b.com phone +1 555 123 4567 id 123456789',
        kind: A2ATransportFailureKind.network,
      ),
    );

    await _collectUntil(
      env.bloc,
      (state) => state.status == A2ADelegationStatus.failed,
      () => env.bloc.add(
        const A2ADelegationStarted(
          prompt: 'do it',
          subjectId: 'patient-1',
        ),
      ),
    );

    final message = env.bloc.state.message ?? '';
    expect(message, isNot(contains('a@b.com')));
    expect(message, isNot(contains('555 123 4567')));
    expect(message, isNot(contains('123456789')));
    expect(message, contains('[REDACTED_EMAIL]'));
  });

  test('cancels an in-flight task and ignores stale completion', () async {
    final completer = Completer<A2ATaskResult>();
    final env = _setup(
      delegateFn: (_, onTask) {
        onTask?.call(_task('task-1', a2a.TaskState.working));
        return completer.future;
      },
    );

    final states = <A2ADelegationUiState>[];
    final subscription = env.bloc.stream.listen(states.add);

    final pollingFuture = env.bloc.stream.firstWhere(
      (state) => state.status == A2ADelegationStatus.polling,
    );
    env.bloc.add(
      const A2ADelegationStarted(
        prompt: 'do it',
        subjectId: 'patient-1',
      ),
    );
    await pollingFuture.timeout(const Duration(seconds: 3));

    final canceledFuture = env.bloc.stream.firstWhere(
      (state) => state.status == A2ADelegationStatus.canceled,
    );
    env.bloc.add(const A2ADelegationCancelRequested());
    await canceledFuture.timeout(const Duration(seconds: 3));

    expect(env.delegator.cancelCalls, 1);

    completer.complete(_completedResult());
    await Future<void>.delayed(const Duration(milliseconds: 30));
    await subscription.cancel();

    expect(
      states.map((state) => state.status),
      containsAllInOrder([
        A2ADelegationStatus.submitting,
        A2ADelegationStatus.polling,
        A2ADelegationStatus.canceled,
      ]),
    );
    expect(
      states.any((state) => state.status == A2ADelegationStatus.completed),
      isFalse,
    );
    expect(env.syncRepository.savedResources, isEmpty);
  });

  test('confirm before a staged result fails without saving', () async {
    final env = _setup();

    await _collectUntil(
      env.bloc,
      (state) => state.status == A2ADelegationStatus.failed,
      () => env.bloc.add(const A2ADelegationConfirmed()),
    );

    expect(env.bloc.state.errorCode, 'not_staged');
    expect(env.syncRepository.savedResources, isEmpty);
    expect(env.syncRepository.cachedSources, isEmpty);
  });
}
