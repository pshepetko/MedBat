import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/a2a/a2a_agent_configuration.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_delegation_settings.dart';

void main() {
  group('A2ADelegationSettings', () {
    test('is disabled by default and cannot delegate', () {
      const settings = A2ADelegationSettings();

      expect(settings.enabled, isFalse);
      expect(settings.consentGiven, isFalse);
      expect(settings.canDelegate, isFalse);
      expect(
        settings.validateForDelegation(),
        isA<A2AConfigurationError>(),
      );
    });

    test('requires separate consent even when enabled', () {
      final settings = A2ADelegationSettings(
        enabled: true,
        endpoint: Uri.parse('https://agent.example.com/a2a'),
      );

      expect(settings.consentGiven, isFalse);
      expect(settings.canDelegate, isFalse);
      final error = settings.validateForDelegation();
      expect(error, isA<A2AConfigurationError>());
      expect(error!.message.toLowerCase(), contains('consent'));
    });

    test('requires an endpoint', () {
      const settings = A2ADelegationSettings(
        enabled: true,
        consentGiven: true,
      );

      expect(settings.canDelegate, isFalse);
      expect(
        settings.validateForDelegation(),
        isA<A2AConfigurationError>(),
      );
    });

    test('accepts a valid HTTPS configuration', () {
      final settings = A2ADelegationSettings(
        enabled: true,
        consentGiven: true,
        endpoint: Uri.parse('https://agent.example.com/a2a'),
        timeout: const Duration(seconds: 20),
      );

      expect(settings.canDelegate, isTrue);
      expect(settings.validateForDelegation(), isNull);

      final config = settings.toAgentConfiguration();
      expect(config.endpoint, settings.endpoint);
      expect(config.timeout, settings.timeout);
      expect(config.auth, isA<A2ANoAuth>());
    });

    test('uses bearer auth when a token is configured', () {
      final settings = A2ADelegationSettings(
        enabled: true,
        consentGiven: true,
        endpoint: Uri.parse('https://agent.example.com/a2a'),
        tokenConfigured: true,
      );

      final config = settings.toAgentConfiguration();
      expect(config.auth, isA<A2ABearerTokenAuth>());
      final auth = config.auth;
      if (auth is A2ABearerTokenAuth) {
        expect(
          auth.secretReference,
          A2ADelegationSettings.tokenReference,
        );
      }
    });

    test('rejects plain HTTP unless localhost is explicitly allowed', () {
      final rejected = A2ADelegationSettings(
        enabled: true,
        consentGiven: true,
        endpoint: Uri.parse('http://agent.example.com/a2a'),
      );
      expect(
        rejected.validateForDelegation(),
        isA<A2AConfigurationError>(),
      );

      final localhost = A2ADelegationSettings(
        enabled: true,
        consentGiven: true,
        endpoint: Uri.parse('http://127.0.0.1:8080/a2a'),
        allowInsecureLocalhost: true,
      );
      expect(localhost.validateForDelegation(), isNull);
    });
  });
}
