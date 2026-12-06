import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/a2a/a2a_agent_card_resolver.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';

import 'fake_dio_adapter.dart';

const _cardBody =
    '{"name":"example-agent","description":"A2A test agent",'
    '"supportedInterfaces":[],"version":"1.0.0","capabilities":{},'
    '"defaultInputModes":[],"defaultOutputModes":[],"skills":[]}';

Dio _dioWith(FakeDioAdapter adapter) {
  final dio = Dio();
  dio.httpClientAdapter = adapter;
  return dio;
}

void main() {
  test('derives the canonical discovery URL from the base URL', () {
    final resolver = A2AAgentCardResolver(
      baseUrl: Uri.parse('https://agent.example.com/a2a'),
      dio: Dio(),
    );
    expect(
      resolver.discoveryUrl.toString(),
      'https://agent.example.com/.well-known/agent-card.json',
    );
  });

  test('rejects plain HTTP for a non-loopback host', () async {
    final adapter = FakeDioAdapter((_) async => jsonResponse(_cardBody));
    final resolver = A2AAgentCardResolver(
      baseUrl: Uri.parse('http://agent.example.com'),
      dio: _dioWith(adapter),
    );

    await expectLater(
      resolver.resolve(),
      throwsA(isA<A2AConfigurationError>()),
    );
    expect(adapter.callCount, 0);
  });

  test('allows plain HTTP for localhost when explicitly enabled', () async {
    final adapter = FakeDioAdapter((_) async => jsonResponse(_cardBody));
    final resolver = A2AAgentCardResolver(
      baseUrl: Uri.parse('http://localhost:8080'),
      dio: _dioWith(adapter),
      allowInsecureLocalhost: true,
    );

    final card = await resolver.resolve();

    expect(card.name, 'example-agent');
    expect(adapter.callCount, 1);
  });

  test('resolves and caches an AgentCard', () async {
    final adapter = FakeDioAdapter((_) async => jsonResponse(_cardBody));
    final resolver = A2AAgentCardResolver(
      baseUrl: Uri.parse('https://agent.example.com'),
      dio: _dioWith(adapter),
    );

    final first = await resolver.resolve();
    final second = await resolver.resolve();

    expect(first.name, 'example-agent');
    expect(identical(first, second), isTrue);
    expect(adapter.callCount, 1);

    await resolver.refresh();
    expect(adapter.callCount, 2);
  });

  test('invalidate forces a refetch', () async {
    final adapter = FakeDioAdapter((_) async => jsonResponse(_cardBody));
    final resolver = A2AAgentCardResolver(
      baseUrl: Uri.parse('https://agent.example.com'),
      dio: _dioWith(adapter),
    );

    await resolver.resolve();
    resolver.invalidate();
    await resolver.resolve();

    expect(adapter.callCount, 2);
  });

  test('maps an HTTP error to a typed transport error', () async {
    final adapter = FakeDioAdapter(
      (_) async => jsonResponse('{}', statusCode: 404),
    );
    final resolver = A2AAgentCardResolver(
      baseUrl: Uri.parse('https://agent.example.com'),
      dio: _dioWith(adapter),
    );

    await expectLater(
      resolver.resolve(),
      throwsA(
        isA<A2ATransportError>().having(
          (error) => error.statusCode,
          'statusCode',
          404,
        ),
      ),
    );
  });

  test('maps malformed JSON to a protocol error', () async {
    final adapter = FakeDioAdapter((_) async => jsonResponse('not-json'));
    final resolver = A2AAgentCardResolver(
      baseUrl: Uri.parse('https://agent.example.com'),
      dio: _dioWith(adapter),
    );

    await expectLater(
      resolver.resolve(),
      throwsA(isA<A2AProtocolError>()),
    );
  });
}
