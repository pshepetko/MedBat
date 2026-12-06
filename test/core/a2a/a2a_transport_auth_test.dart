import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/a2a/a2a_agent_configuration.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/a2a/a2a_secret_resolver.dart';
import 'package:medbat/core/a2a/a2a_transport_auth.dart';

class _CountingResolver implements A2ASecretResolver {
  _CountingResolver(this.result);

  final A2ASecretResolution result;
  int calls = 0;

  @override
  Future<A2ASecretResolution> resolve(String referenceId) async {
    calls++;
    return result;
  }
}

void main() {
  group('header name validation', () {
    test('accepts valid tokens', () {
      expect(isValidA2AHeaderName('X-Api-Key'), isTrue);
      expect(isValidA2AHeaderName('X_Custom.1'), isTrue);
    });

    test('rejects empty, spaced, and separated names', () {
      expect(isValidA2AHeaderName(''), isFalse);
      expect(isValidA2AHeaderName('Bad Header'), isFalse);
      expect(isValidA2AHeaderName('X-Test:foo'), isFalse);
      expect(isValidA2AHeaderName('X-Test\nInjected'), isFalse);
    });

    test('rejects reserved transport and credential headers', () {
      for (final name in [
        'Host',
        'Content-Type',
        'Content-Length',
        'Authorization',
        'Cookie',
      ]) {
        final error = a2aAuthHeaderNameError(
          A2AHeaderAuth(headerName: name, secretReference: 'ref'),
        );
        expect(error, isNotNull, reason: name);
      }
    });

    test('accepts a non-reserved custom header', () {
      expect(
        a2aAuthHeaderNameError(
          const A2AHeaderAuth(
            headerName: 'X-Api-Key',
            secretReference: 'ref',
          ),
        ),
        isNull,
      );
    });

    test('bearer auth has no header-name validation', () {
      expect(
        a2aAuthHeaderNameError(
          const A2ABearerTokenAuth(secretReference: 'ref'),
        ),
        isNull,
      );
    });
  });

  group('secret sanitization', () {
    test('redacts Authorization header material', () {
      final sanitized = sanitizeA2ASecrets(
        'failed: Authorization: Bearer abc.def.ghi while sending',
      );
      expect(sanitized, isNot(contains('abc.def.ghi')));
      expect(sanitized, contains('[REDACTED]'));
    });

    test('redacts Cookie and X-Api-Key material', () {
      final sanitized = sanitizeA2ASecrets(
        'Cookie: session=123; X-Api-Key=secret-key',
      );
      expect(sanitized, isNot(contains('session=123')));
      expect(sanitized, isNot(contains('secret-key')));
    });

    test('redacts bare bearer tokens', () {
      final sanitized = sanitizeA2ASecrets('token was Bearer abc123');
      expect(sanitized, isNot(contains('abc123')));
    });

    test('leaves ordinary text untouched', () {
      expect(
        sanitizeA2ASecrets('A2A request timed out.'),
        'A2A request timed out.',
      );
    });
  });

  group('a2aAuthHeadersProvider', () {
    test('no-auth never invokes the resolver', () async {
      final resolver = _CountingResolver(
        const A2ASecretResolved(value: 'unused'),
      );
      final provider = a2aAuthHeadersProvider(
        auth: const A2ANoAuth(),
        resolver: resolver,
      );

      expect(await provider(), isEmpty);
      expect(resolver.calls, 0);
    });

    test('bearer auth resolves lazily into an Authorization header', () async {
      final resolver = _CountingResolver(
        const A2ASecretResolved(value: 'token-value'),
      );
      final provider = a2aAuthHeadersProvider(
        auth: const A2ABearerTokenAuth(secretReference: 'ref'),
        resolver: resolver,
      );

      expect(resolver.calls, 0);
      expect(await provider(), {'Authorization': 'Bearer token-value'});
      expect(resolver.calls, 1);
    });

    test('custom header auth places the secret in the configured header',
        () async {
      final resolver = _CountingResolver(
        const A2ASecretResolved(value: 'api-key-value'),
      );
      final provider = a2aAuthHeadersProvider(
        auth: const A2AHeaderAuth(
          headerName: 'X-Api-Key',
          secretReference: 'ref',
        ),
        resolver: resolver,
      );

      expect(await provider(), {'X-Api-Key': 'api-key-value'});
    });

    test('missing secret throws a typed auth error before dispatch', () async {
      final resolver = _CountingResolver(
        const A2ASecretMissing(referenceId: 'ref', reason: 'absent'),
      );
      final provider = a2aAuthHeadersProvider(
        auth: const A2ABearerTokenAuth(secretReference: 'ref'),
        resolver: resolver,
      );

      await expectLater(
        provider(),
        throwsA(
          isA<A2ATransportError>().having(
            (error) => error.kind,
            'kind',
            A2ATransportFailureKind.auth,
          ),
        ),
      );
    });

    test('empty resolved secret fails closed', () async {
      final resolver = _CountingResolver(
        const A2ASecretResolved(value: ''),
      );
      final provider = a2aAuthHeadersProvider(
        auth: const A2ABearerTokenAuth(secretReference: 'ref'),
        resolver: resolver,
      );

      await expectLater(
        provider(),
        throwsA(isA<A2ATransportError>()),
      );
    });

    test('reserved custom header is rejected before resolving', () async {
      final resolver = _CountingResolver(
        const A2ASecretResolved(value: 'unused'),
      );
      final provider = a2aAuthHeadersProvider(
        auth: const A2AHeaderAuth(
          headerName: 'Content-Type',
          secretReference: 'ref',
        ),
        resolver: resolver,
      );

      await expectLater(
        provider(),
        throwsA(isA<A2ATransportError>()),
      );
      expect(resolver.calls, 0);
    });
  });
}
