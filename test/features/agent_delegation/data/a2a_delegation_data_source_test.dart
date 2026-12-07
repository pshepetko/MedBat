import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/a2a/a2a_delegation_state.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_data_source.dart';
import 'package:medbat/core/a2a/a2a_protocol.dart' as a2a;

class _NoopTransport implements a2a.A2ATransport {
  @override
  Future<a2a.JsonRpcResponse> send(a2a.JsonRpcRequest request) async {
    throw UnimplementedError('Transport must not be used in unit tests');
  }
}

class _FakeClient extends a2a.A2AClient {
  _FakeClient({
    this.onSend,
    this.onGet,
    this.onCancel,
  }) : super(transport: _NoopTransport());

  final Future<a2a.SendMessageResponse> Function(
    a2a.SendMessageRequest request,
  )? onSend;
  final Future<a2a.Task> Function(a2a.GetTaskRequest request)? onGet;
  final Future<a2a.Task> Function(a2a.CancelTaskRequest request)? onCancel;

  final List<a2a.SendMessageRequest> sendRequests = [];
  final List<a2a.GetTaskRequest> getRequests = [];
  final List<a2a.CancelTaskRequest> cancelRequests = [];

  @override
  Future<a2a.SendMessageResponse> sendMessage(
    a2a.SendMessageRequest request,
  ) {
    sendRequests.add(request);
    final handler = onSend;
    if (handler == null) throw StateError('Unexpected sendMessage');
    return handler(request);
  }

  @override
  Future<a2a.Task> getTask(a2a.GetTaskRequest request) {
    getRequests.add(request);
    final handler = onGet;
    if (handler == null) throw StateError('Unexpected getTask');
    return handler(request);
  }

  @override
  Future<a2a.Task> cancelTask(a2a.CancelTaskRequest request) {
    cancelRequests.add(request);
    final handler = onCancel;
    if (handler == null) throw StateError('Unexpected cancelTask');
    return handler(request);
  }
}

class _FakeClock {
  DateTime current = DateTime.utc(2026, 1, 1);

  DateTime now() => current;

  Future<void> sleep(Duration duration) async {
    current = current.add(duration);
  }
}

a2a.Task _task(
  String id,
  a2a.TaskState state, {
  List<a2a.Artifact> artifacts = const [],
  a2a.Message? message,
}) {
  return a2a.Task(
    id: id,
    contextId: 'ctx-1',
    status: a2a.TaskStatus(state: state, message: message),
    artifacts: artifacts,
  );
}

a2a.Artifact _jsonArtifact(Object? data) {
  return a2a.Artifact(
    artifactId: 'artifact-1',
    parts: [a2a.Part(content: a2a.DataContent(data))],
  );
}

A2ADelegationDataSource _source(
  _FakeClient client, {
  int maxAttempts = 5,
  Duration interval = Duration.zero,
  Duration deadline = const Duration(minutes: 1),
  A2ASleep? sleep,
  A2AClock? clock,
}) {
  return A2ADelegationDataSource(
    client: client,
    polling: A2APollingPolicy(
      maxAttempts: maxAttempts,
      interval: interval,
      deadline: deadline,
    ),
    sleep: sleep,
    clock: clock,
  );
}

Matcher _timeoutErrorWith(String fragment) {
  return isA<A2ATransportError>()
      .having(
        (error) => error.kind,
        'kind',
        A2ATransportFailureKind.timeout,
      )
      .having(
        (error) => error.message,
        'message',
        contains(fragment),
      );
}

void main() {
  test('sends returnImmediately and polls until a terminal state', () async {
    var getCalls = 0;
    final client = _FakeClient(
      onSend: (_) async => a2a.TaskResponse(
        _task('t1', a2a.TaskState.working),
      ),
      onGet: (_) async {
        getCalls++;
        if (getCalls < 2) {
          return _task('t1', a2a.TaskState.working);
        }
        return _task(
          't1',
          a2a.TaskState.completed,
          artifacts: [_jsonArtifact({'ok': true})],
        );
      },
    );

    final result = await _source(client).delegate(prompt: 'summarize');

    expect(result.state, A2ADelegationState.completed);
    expect(result.jsonObject, {'ok': true});
    expect(getCalls, 2);

    final sent = client.sendRequests.single;
    expect(sent.configuration?.returnImmediately, isTrue);
    expect(
      sent.configuration?.acceptedOutputModes,
      contains('application/json'),
    );

    final content = sent.message.parts.first.content;
    expect(content, isA<a2a.TextContent>());
    if (content is a2a.TextContent) {
      expect(content.text, contains('valid JSON object'));
      expect(content.text, contains('summarize'));
    }
  });

  test('returns immediately when SendMessage already returns a terminal task',
      () async {
    final client = _FakeClient(
      onSend: (_) async => a2a.TaskResponse(
        _task(
          't1',
          a2a.TaskState.completed,
          artifacts: [_jsonArtifact({'done': true})],
        ),
      ),
    );

    final result = await _source(client).delegate(prompt: 'do it');

    expect(result.state, A2ADelegationState.completed);
    expect(result.jsonObject, {'done': true});
    expect(client.getRequests, isEmpty);
  });

  test('handles a direct MessageResponse without polling', () async {
    final client = _FakeClient(
      onSend: (_) async => const a2a.MessageResponse(
        a2a.Message(
          messageId: 'm-1',
          role: a2a.Role.agent,
          parts: [
            a2a.Part(
              content: a2a.TextContent('```json\n{"x":1}\n```'),
            ),
          ],
        ),
      ),
    );

    final result = await _source(client).delegate(prompt: 'do it');

    expect(result.state, A2ADelegationState.unknown);
    expect(result.jsonObject, {'x': 1});
    expect(client.getRequests, isEmpty);
  });

  test('throws a timeout error when the polling attempt limit is exhausted',
      () async {
    final client = _FakeClient(
      onSend: (_) async => a2a.TaskResponse(
        _task('t1', a2a.TaskState.working),
      ),
      onGet: (_) async => _task('t1', a2a.TaskState.working),
    );

    await expectLater(
      _source(client, maxAttempts: 3).delegate(prompt: 'do it'),
      throwsA(_timeoutErrorWith('limit')),
    );
    expect(client.getRequests, hasLength(2));
  });

  test('throws a timeout error when the deadline is exceeded', () async {
    final clock = _FakeClock();
    final client = _FakeClient(
      onSend: (_) async => a2a.TaskResponse(
        _task('t1', a2a.TaskState.working),
      ),
      onGet: (_) async => _task('t1', a2a.TaskState.working),
    );

    await expectLater(
      _source(
        client,
        maxAttempts: 10,
        interval: const Duration(seconds: 2),
        deadline: const Duration(seconds: 5),
        sleep: clock.sleep,
        clock: clock.now,
      ).delegate(prompt: 'do it'),
      throwsA(_timeoutErrorWith('deadline')),
    );
    expect(client.getRequests, hasLength(2));
  });

  test('cancelTask delegates to CancelTask and returns the task', () async {
    final client = _FakeClient(
      onCancel: (request) async => _task(
        request.id,
        a2a.TaskState.canceled,
      ),
    );

    final task = await _source(client).cancelTask('t9');

    expect(task.id, 't9');
    expect(task.status.state, a2a.TaskState.canceled);
    expect(client.cancelRequests.single.id, 't9');
  });

  test('maps remote operation failures to typed errors', () async {
    final client = _FakeClient(
      onSend: (_) async => throw a2a.A2ARemoteOperationException(
        code: 42,
        message: 'Authorization: Bearer leaked-token',
      ),
    );

    await expectLater(
      _source(client).delegate(prompt: 'do it'),
      throwsA(
        isA<A2ARemoteOperationError>()
            .having((error) => error.code, 'code', 42)
            .having(
              (error) => error.message,
              'message',
              isNot(contains('leaked-token')),
            ),
      ),
    );
  });

  test('maps protocol failures to typed errors', () async {
    final client = _FakeClient(
      onSend: (_) async => throw a2a.A2AProtocolException('bad payload'),
    );

    await expectLater(
      _source(client).delegate(prompt: 'do it'),
      throwsA(isA<A2AProtocolError>()),
    );
  });

  test('rejects an empty prompt before dispatch', () async {
    final client = _FakeClient();

    await expectLater(
      _source(client).delegate(prompt: '   '),
      throwsA(isA<A2AConfigurationError>()),
    );
    expect(client.sendRequests, isEmpty);
  });
}
