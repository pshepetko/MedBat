import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/a2a/a2a_agent_configuration.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';

A2AAgentConfiguration _config({
  String id = 'example-agent',
  String name = 'External A2A Agent',
  Uri? endpoint,
  Duration timeout = const Duration(seconds: 30),
  bool allowInsecureLocalhost = false,
  A2AAuthConfiguration auth = const A2ANoAuth(),
}) {
  return A2AAgentConfiguration(
    id: id,
    name: name,
    endpoint: endpoint ?? Uri.parse('https://agent.example.com/a2a'),
    timeout: timeout,
    allowInsecureLocalhost: allowInsecureLocalhost,
    auth: auth,
  );
}

void main() {
  group('A2AAgentConfiguration.validate', () {
    test('accepts an HTTPS execution endpoint', () {
      expect(_config().validate(), isNull);
    });

    test('rejects empty id', () {
      expect(_config(id: '  ').validate(), isA<A2AConfigurationError>());
    });

    test('rejects empty name', () {
      expect(_config(name: '').validate(), isA<A2AConfigurationError>());
    });

    test('rejects a non-positive timeout', () {
      expect(
        _config(timeout: Duration.zero).validate(),
        isA<A2AConfigurationError>(),
      );
    });

    test('rejects the AgentCard discovery URL', () {
      final config = _config(
        endpoint: Uri.parse(
          'https://agent.example.com/.well-known/agent-card.json',
        ),
      );
      expect(config.validate(), isA<A2AConfigurationError>());
    });

    test('rejects plain HTTP without the explicit localhost flag', () {
      final config = _config(
        endpoint: Uri.parse('http://localhost:8080/a2a'),
      );
      expect(config.validate(), isA<A2AConfigurationError>());
    });

    test('allows plain HTTP for localhost when explicitly enabled', () {
      final config = _config(
        endpoint: Uri.parse('http://localhost:8080/a2a'),
        allowInsecureLocalhost: true,
      );
      expect(config.validate(), isNull);
    });

    test('allows plain HTTP for 127.0.0.1 when explicitly enabled', () {
      final config = _config(
        endpoint: Uri.parse('http://127.0.0.1:8080/a2a'),
        allowInsecureLocalhost: true,
      );
      expect(config.validate(), isNull);
    });

    test('rejects plain HTTP for a non-loopback host even when enabled', () {
      final config = _config(
        endpoint: Uri.parse('http://agent.example.com/a2a'),
        allowInsecureLocalhost: true,
      );
      expect(config.validate(), isA<A2AConfigurationError>());
    });

    test('rejects non-HTTP(S) schemes', () {
      final config = _config(
        endpoint: Uri.parse('ftp://agent.example.com/a2a'),
      );
      expect(config.validate(), isA<A2AConfigurationError>());
    });

    test('rejects endpoints embedding credentials', () {
      final config = _config(
        endpoint: Uri.parse('https://user:pass@agent.example.com/a2a'),
      );
      expect(config.validate(), isA<A2AConfigurationError>());
    });

    test('validateOrThrow throws a typed configuration error', () {
      expect(
        () => _config(id: '').validateOrThrow(),
        throwsA(isA<A2AConfigurationError>()),
      );
    });
  });

  group('isAgentCardDiscoveryUrl', () {
    test('detects the canonical discovery path', () {
      expect(
        isAgentCardDiscoveryUrl(
          Uri.parse('https://agent.example.com/.well-known/agent-card.json'),
        ),
        isTrue,
      );
    });

    test('detects a nested discovery path', () {
      expect(
        isAgentCardDiscoveryUrl(
          Uri.parse(
            'https://agent.example.com/base/.well-known/agent-card.json',
          ),
        ),
        isTrue,
      );
    });

    test('returns false for an execution endpoint', () {
      expect(
        isAgentCardDiscoveryUrl(
          Uri.parse('https://agent.example.com/a2a'),
        ),
        isFalse,
      );
    });
  });

  test('isLoopbackA2AHost only matches loopback names', () {
    expect(isLoopbackA2AHost('localhost'), isTrue);
    expect(isLoopbackA2AHost('LOCALHOST'), isTrue);
    expect(isLoopbackA2AHost('127.0.0.1'), isTrue);
    expect(isLoopbackA2AHost('192.168.0.1'), isFalse);
  });
}
