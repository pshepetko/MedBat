import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/a2a/dio_a2a_transport.dart';
import 'package:medbat/core/a2a/a2a_protocol.dart' as a2a;

import 'fake_dio_adapter.dart';

const _successBody =
    '{"jsonrpc":"2.0","id":1,"result":{"task":{"id":"task-1",'
    '"status":{"state":"TASK_STATE_WORKING"}}}}';

a2a.JsonRpcRequest _request() {
  return const a2a.JsonRpcRequest(
    jsonrpc: '2.0',
    id: 1,
    method: 'SendMessage',
    params: {},
  );
}

Dio _dioWith(FakeDioAdapter adapter) {
  final dio = Dio();
  dio.httpClientAdapter = adapter;
  return dio;
}

TypeMatcher<A2ATransportError> _transportError(
  A2ATransportFailureKind kind,
) {
  return isA<A2ATransportError>().having(
    (error) => error.kind,
    'kind',
    kind,
  );
}

void main() {
  test('returns a decoded JSON-RPC success response', () async {
    final adapter = FakeDioAdapter(
      (_) async => jsonResponse(_successBody),
    );
    final transport = DioA2ATransport(
      endpoint: Uri.parse('https://agent.example.com/a2a'),
      dio: _dioWith(adapter),
    );

    final response = await transport.send(_request());

    expect(response, isA<a2a.JsonRpcSuccessResponse>());
    expect(response.id, 1);
    expect(adapter.callCount, 1);
  });

  test('applies lazily resolved auth headers to the request', () async {
    final adapter = FakeDioAdapter(
      (_) async => jsonResponse(_successBody),
    );
    final transport = DioA2ATransport(
      endpoint: Uri.parse('https://agent.example.com/a2a'),
      dio: _dioWith(adapter),
      authHeaders: () async => {'Authorization': 'Bearer token'},
    );

    await transport.send(_request());

    expect(
      adapter.lastRequest?.headers['Authorization'],
      'Bearer token',
    );
  });

  test('does not let default headers override transport-managed headers',
      () async {
    final adapter = FakeDioAdapter(
      (_) async => jsonResponse(_successBody),
    );
    final transport = DioA2ATransport(
      endpoint: Uri.parse('https://agent.example.com/a2a'),
      dio: _dioWith(adapter),
      defaultHeaders: {
        'Content-Type': 'text/plain',
        'X-Environment': 'test',
      },
    );

    await transport.send(_request());

    expect(
      adapter.lastRequest?.headers['Content-Type'],
      'application/json',
    );
    expect(adapter.lastRequest?.headers['X-Environment'], 'test');
  });

  test('maps an HTTP error response to an httpStatus error', () async {
    final adapter = FakeDioAdapter(
      (_) async => jsonResponse('{"error":"boom"}', statusCode: 500),
    );
    final transport = DioA2ATransport(
      endpoint: Uri.parse('https://agent.example.com/a2a'),
      dio: _dioWith(adapter),
    );

    await expectLater(
      transport.send(_request()),
      throwsA(
        _transportError(A2ATransportFailureKind.httpStatus).having(
          (error) => error.statusCode,
          'statusCode',
          500,
        ),
      ),
    );
  });

  test('maps a timeout to a timeout error', () async {
    final adapter = FakeDioAdapter(
      (options) async => throw DioException(
        requestOptions: options,
        type: DioExceptionType.receiveTimeout,
      ),
    );
    final transport = DioA2ATransport(
      endpoint: Uri.parse('https://agent.example.com/a2a'),
      dio: _dioWith(adapter),
    );

    await expectLater(
      transport.send(_request()),
      throwsA(_transportError(A2ATransportFailureKind.timeout)),
    );
  });

  test('maps a connection failure to a network error', () async {
    final adapter = FakeDioAdapter(
      (options) async => throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      ),
    );
    final transport = DioA2ATransport(
      endpoint: Uri.parse('https://agent.example.com/a2a'),
      dio: _dioWith(adapter),
    );

    await expectLater(
      transport.send(_request()),
      throwsA(_transportError(A2ATransportFailureKind.network)),
    );
  });

  test('maps malformed JSON to a protocol error', () async {
    final adapter = FakeDioAdapter(
      (_) async => jsonResponse('not-json'),
    );
    final transport = DioA2ATransport(
      endpoint: Uri.parse('https://agent.example.com/a2a'),
      dio: _dioWith(adapter),
    );

    await expectLater(
      transport.send(_request()),
      throwsA(isA<A2AProtocolError>()),
    );
  });

  test('fails closed before dispatch when auth resolution fails', () async {
    final adapter = FakeDioAdapter(
      (_) async => jsonResponse(_successBody),
    );
    final transport = DioA2ATransport(
      endpoint: Uri.parse('https://agent.example.com/a2a'),
      dio: _dioWith(adapter),
      authHeaders: () async => throw const A2ATransportError(
        'secret missing',
        kind: A2ATransportFailureKind.auth,
      ),
    );

    await expectLater(
      transport.send(_request()),
      throwsA(_transportError(A2ATransportFailureKind.auth)),
    );
    expect(adapter.callCount, 0);
  });

  test('wraps an unexpected auth provider failure as an auth error', () async {
    final adapter = FakeDioAdapter(
      (_) async => jsonResponse(_successBody),
    );
    final transport = DioA2ATransport(
      endpoint: Uri.parse('https://agent.example.com/a2a'),
      dio: _dioWith(adapter),
      authHeaders: () async => throw StateError('Authorization: leaked'),
    );

    await expectLater(
      transport.send(_request()),
      throwsA(
        _transportError(A2ATransportFailureKind.auth).having(
          (error) => error.message,
          'message',
          isNot(contains('leaked')),
        ),
      ),
    );
    expect(adapter.callCount, 0);
  });
}
