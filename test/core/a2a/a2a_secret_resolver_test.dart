import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/a2a/a2a_agent_configuration.dart';
import 'package:medbat/core/a2a/a2a_secret_resolver.dart';

class _FakeStore implements A2ASecureSecretStore {
  _FakeStore({Map<String, String>? values, this.error})
      : values = values ?? <String, String>{};

  final Map<String, String> values;
  Object? error;
  final List<String> reads = [];

  @override
  Future<String?> read(String key) async {
    reads.add(key);
    if (error != null) throw error!;
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    if (error != null) throw error!;
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    if (error != null) throw error!;
    values.remove(key);
  }
}

void main() {
  test('FailClosedA2ASecretResolver always fails closed', () async {
    const resolver = FailClosedA2ASecretResolver();
    final result = await resolver.resolve('ref-1');
    expect(result, isA<A2ASecretUnsupported>());
    expect((result as A2ASecretUnsupported).referenceId, 'ref-1');
  });

  group('SecureStorageA2ASecretResolver', () {
    test('resolves a stored secret', () async {
      final store = _FakeStore(
        values: {'medbat.a2a.secret.ref-1': 'super-secret'},
      );
      final resolver = SecureStorageA2ASecretResolver(store: store);

      final result = await resolver.resolve('ref-1');

      expect(result, isA<A2ASecretResolved>());
      expect((result as A2ASecretResolved).value, 'super-secret');
      expect(store.reads, ['medbat.a2a.secret.ref-1']);
    });

    test('returns missing for an absent reference', () async {
      final resolver = SecureStorageA2ASecretResolver(store: _FakeStore());
      final result = await resolver.resolve('missing');
      expect(result, isA<A2ASecretMissing>());
    });

    test('returns missing for an empty stored value', () async {
      final store = _FakeStore(values: {'medbat.a2a.secret.ref': ''});
      final resolver = SecureStorageA2ASecretResolver(store: store);
      final result = await resolver.resolve('ref');
      expect(result, isA<A2ASecretMissing>());
    });

    test('returns missing for an empty reference', () async {
      final store = _FakeStore();
      final resolver = SecureStorageA2ASecretResolver(store: store);
      final result = await resolver.resolve('');
      expect(result, isA<A2ASecretMissing>());
      expect(store.reads, isEmpty);
    });

    test('returns unavailable on a platform failure', () async {
      final store = _FakeStore(
        error: PlatformException(code: 'unavailable'),
      );
      final resolver = SecureStorageA2ASecretResolver(store: store);
      final result = await resolver.resolve('ref');
      expect(result, isA<A2ASecretUnavailable>());
    });

    test('returns unavailable on an unexpected store failure', () async {
      final store = _FakeStore(error: StateError('boom'));
      final resolver = SecureStorageA2ASecretResolver(store: store);
      final result = await resolver.resolve('ref');
      expect(result, isA<A2ASecretUnavailable>());
      expect(
        (result as A2ASecretUnavailable).reason,
        isNot(contains('boom')),
      );
    });

    test('saves and removes secrets without throwing', () async {
      final store = _FakeStore();
      final resolver = SecureStorageA2ASecretResolver(
        store: store,
        keyPrefix: 'p.',
      );

      expect(await resolver.saveSecret('ref', 'value'), isTrue);
      expect(store.values['p.ref'], 'value');
      expect(await resolver.removeSecret('ref'), isTrue);
      expect(store.values.containsKey('p.ref'), isFalse);
    });
  });

  test('configuredA2ASecretReference only reads trusted config', () {
    expect(
      configuredA2ASecretReference(const A2ANoAuth()),
      isNull,
    );
    expect(
      configuredA2ASecretReference(
        const A2ABearerTokenAuth(secretReference: 'bearer-ref'),
      ),
      'bearer-ref',
    );
    expect(
      configuredA2ASecretReference(
        const A2AHeaderAuth(
          headerName: 'X-Api-Key',
          secretReference: 'header-ref',
        ),
      ),
      'header-ref',
    );
  });
}
