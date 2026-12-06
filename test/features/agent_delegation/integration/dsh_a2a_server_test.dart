import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/a2a/a2a_agent_configuration.dart';
import 'package:medbat/core/a2a/a2a_client_factory.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/a2a/a2a_delegation_state.dart';
import 'package:medbat/core/a2a/a2a_secret_resolver.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_data_source.dart';
import 'package:medbat/core/a2a/a2a_protocol.dart' as a2a;

enum _MockMode { normal, failSend, alwaysWorking }

class _MockDshA2AServer {
  _MockDshA2AServer({this.mode = _MockMode.normal});

  final _MockMode mode;
  late HttpServer _server;

  int sendCalls = 0;
  int getTaskCalls = 0;
  int cancelCalls = 0;
  final List<String> methods = [];

  int get port => _server.port;

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen(_handle);
  }

  Future<void> stop() => _server.close(force: true);

  Future<void> _handle(HttpRequest request) async {
    final raw = await utf8.decoder.bind(request).join();
    final decoded = _decode(raw);
    final method = _method(decoded);
    final id = decoded?['id'];
    methods.add(method);

    final Map<String, dynamic> payload;
    switch (method) {
      case 'SendMessage':
        sendCalls++;
        if (mode == _MockMode.failSend) {
          payload = _error(
            id,
            -32000,
            'boom Authorization: Bearer leaked-secret',
          );
        } else {
          payload = _wrappedTask(id, _workingTask());
        }
      case 'GetTask':
        getTaskCalls++;
        if (mode == _MockMode.alwaysWorking) {
          payload = _taskResult(id, _workingTask());
        } else if (getTaskCalls < 2) {
          payload = _taskResult(id, _workingTask());
        } else {
          payload = _taskResult(id, _completedTask());
        }
      case 'CancelTask':
        cancelCalls++;
        payload = _taskResult(id, _canceledTask());
      default:
        payload = _error(id, -32601, 'Method not found');
    }

    request.response.headers.contentType = ContentType.json;
    request.response.write(jsonEncode(payload));
    await request.response.close();
  }

  Map<String, dynamic>? _decode(String raw) {
    try {
      final value = jsonDecode(raw);
      if (value is Map<String, dynamic>) return value;
      if (value is Map) return Map<String, dynamic>.from(value);
    } on FormatException {
      return null;
    }
    return null;
  }

  String _method(Map<String, dynamic>? body) {
    final method = body?['method'];
    return method is String ? method : '';
  }

  Map<String, dynamic> _wrappedTask(
    Object? id,
    Map<String, dynamic> task,
  ) {
    return {
      'jsonrpc': '2.0',
      'id': id,
      'result': {'task': task},
    };
  }

  Map<String, dynamic> _taskResult(
    Object? id,
    Map<String, dynamic> task,
  ) {
    return {
      'jsonrpc': '2.0',
      'id': id,
      'result': task,
    };
  }

  Map<String, dynamic> _error(Object? id, int code, String message) {
    return {
      'jsonrpc': '2.0',
      'id': id,
      'error': {'code': code, 'message': message},
    };
  }

  Map<String, dynamic> _workingTask() {
    return {
      'id': 'task-1',
      'contextId': 'ctx-1',
      'status': {'state': 'TASK_STATE_WORKING'},
    };
  }

  Map<String, dynamic> _completedTask() {
    return {
      'id': 'task-1',
      'contextId': 'ctx-1',
      'status': {'state': 'TASK_STATE_COMPLETED'},
      'artifacts': [
        {
          'artifactId': 'artifact-1',
          'parts': [
            {
              'data': {'summary': 'ok', 'value': 42},
            },
          ],
        },
      ],
    };
  }

  Map<String, dynamic> _canceledTask() {
    return {
      'id': 'task-1',
      'contextId': 'ctx-1',
      'status': {'state': 'TASK_STATE_CANCELED'},
    };
  }
}

A2ADelegationDataSource _source(
  _MockDshA2AServer server, {
  int maxAttempts = 5,
  Duration interval = Duration.zero,
  Duration deadline = const Duration(seconds: 5),
}) {
  final configuration = A2AAgentConfiguration(
    id: 'example-agent',
    name: 'External A2A Agent',
    endpoint: Uri.parse('http://127.0.0.1:${server.port}/a2a'),
    timeout: const Duration(seconds: 10),
    allowInsecureLocalhost: true,
  );
  final clientFactory = DefaultA2AClientFactory(
    Dio(),
    const FailClosedA2ASecretResolver(),
  );
  return A2ADelegationDataSource.fromConfiguration(
    clientFactory: clientFactory,
    configuration: configuration,
    polling: A2APollingPolicy(
      maxAttempts: maxAttempts,
      interval: interval,
      deadline: deadline,
    ),
  );
}

Future<void> _withServer(
  _MockMode mode,
  Future<void> Function(_MockDshA2AServer server) body,
) async {
  final server = _MockDshA2AServer(mode: mode);
  await server.start();
  try {
    await body(server);
  } finally {
    await server.stop();
  }
}

void main() {
  test('SendMessage → GetTask working → completed returns structured JSON',
      () async {
    await _withServer(_MockMode.normal, (server) async {
      final source = _source(server);
      final taskStates = <a2a.TaskState>[];

      final result = await source.delegate(
        prompt: 'Return the structured summary',
        onTask: (task) => taskStates.add(task.status.state),
      );

      expect(result.state, A2ADelegationState.completed);
      expect(result.jsonObject, {'summary': 'ok', 'value': 42});
      expect(server.sendCalls, 1);
      expect(server.getTaskCalls, 2);
      expect(
        server.methods,
        containsAllInOrder(['SendMessage', 'GetTask', 'GetTask']),
      );
      expect(
        taskStates,
        [
          a2a.TaskState.working,
          a2a.TaskState.working,
          a2a.TaskState.completed,
        ],
      );
    });
  });

  test('CancelTask returns the canceled task', () async {
    await _withServer(_MockMode.normal, (server) async {
      final source = _source(server);

      final task = await source.cancelTask('task-1');

      expect(task.status.state, a2a.TaskState.canceled);
      expect(server.cancelCalls, 1);
      expect(server.methods, contains('CancelTask'));
    });
  });

  test('remote JSON-RPC errors are typed and sanitized', () async {
    await _withServer(_MockMode.failSend, (server) async {
      final source = _source(server);

      await expectLater(
        source.delegate(prompt: 'fail please'),
        throwsA(
          isA<A2ARemoteOperationError>()
              .having((error) => error.code, 'code', -32000)
              .having(
                (error) => error.message,
                'message',
                isNot(contains('leaked-secret')),
              ),
        ),
      );
    });
  });

  test('bounded polling stops at the attempt limit', () async {
    await _withServer(_MockMode.alwaysWorking, (server) async {
      final source = _source(server, maxAttempts: 2);

      await expectLater(
        source.delegate(prompt: 'never finish'),
        throwsA(
          isA<A2ATransportError>()
              .having(
                (error) => error.kind,
                'kind',
                A2ATransportFailureKind.timeout,
              )
              .having(
                (error) => error.message,
                'message',
                contains('limit'),
              ),
        ),
      );
      expect(server.getTaskCalls, 1);
    });
  });
}
