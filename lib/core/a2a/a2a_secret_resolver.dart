import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:medbat/core/a2a/a2a_agent_configuration.dart';

/// Narrow secret-store seam so the resolver can be tested without platform
/// plugins. The production implementation is backed by `flutter_secure_storage`.
abstract interface class A2ASecureSecretStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);
}

/// Production [A2ASecureSecretStore] backed by `flutter_secure_storage`.
///
/// Secrets are never written to `SharedPreferences` or logs.
class FlutterSecureStorageA2ASecretStore implements A2ASecureSecretStore {
  FlutterSecureStorageA2ASecretStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Resolves endpoint credentials for configured A2A Agents.
///
/// Implementations MUST fail closed: never throw, never log, never persist the
/// resolved material, and never interpret the opaque reference as the secret.
abstract interface class A2ASecretResolver {
  Future<A2ASecretResolution> resolve(String referenceId);
}

/// Outcome of resolving an endpoint secret reference.
sealed class A2ASecretResolution {
  const A2ASecretResolution();
}

/// The secret was resolved. The value is ephemeral and must never be persisted.
final class A2ASecretResolved extends A2ASecretResolution {
  const A2ASecretResolved({required this.value});

  final String value;
}

/// The trusted store has no entry for the reference.
final class A2ASecretMissing extends A2ASecretResolution {
  const A2ASecretMissing({required this.referenceId, required this.reason});

  final String referenceId;
  final String reason;
}

/// The trusted store is reachable but currently unavailable.
final class A2ASecretUnavailable extends A2ASecretResolution {
  const A2ASecretUnavailable({required this.referenceId, required this.reason});

  final String referenceId;
  final String reason;
}

/// No trusted secret source supports this reference or platform.
final class A2ASecretUnsupported extends A2ASecretResolution {
  const A2ASecretUnsupported({required this.referenceId, required this.reason});

  final String referenceId;
  final String reason;
}

/// Extracts the opaque configured secret reference for [auth], or `null`.
String? configuredA2ASecretReference(A2AAuthConfiguration auth) {
  return switch (auth) {
    A2ABearerTokenAuth(:final secretReference) => secretReference,
    A2AHeaderAuth(:final secretReference) => secretReference,
    A2ANoAuth() => null,
  };
}

/// Default fail-closed resolver used when no trusted secret source is wired.
class FailClosedA2ASecretResolver implements A2ASecretResolver {
  const FailClosedA2ASecretResolver();

  @override
  Future<A2ASecretResolution> resolve(String referenceId) async {
    return A2ASecretUnsupported(
      referenceId: referenceId,
      reason: 'No trusted A2A secret source is configured; failing closed.',
    );
  }
}

/// Resolver backed by `flutter_secure_storage`.
///
/// Resolution never throws: missing keys, empty values, and platform failures
/// are reported as typed, fail-closed results. The resolved value is returned
/// only to the caller and is never logged or persisted by this class.
class SecureStorageA2ASecretResolver implements A2ASecretResolver {
  SecureStorageA2ASecretResolver({
    A2ASecureSecretStore? store,
    this.keyPrefix = 'medbat.a2a.secret.',
  }) : _store = store ?? FlutterSecureStorageA2ASecretStore();

  final A2ASecureSecretStore _store;
  final String keyPrefix;

  @override
  Future<A2ASecretResolution> resolve(String referenceId) async {
    if (referenceId.isEmpty) {
      return A2ASecretMissing(
        referenceId: referenceId,
        reason: 'Secret reference is empty.',
      );
    }
    try {
      final value = await _store.read(_keyFor(referenceId));
      if (value == null || value.isEmpty) {
        return A2ASecretMissing(
          referenceId: referenceId,
          reason: 'No secret is stored for the configured reference.',
        );
      }
      return A2ASecretResolved(value: value);
    } on PlatformException {
      return A2ASecretUnavailable(
        referenceId: referenceId,
        reason: 'The secure secret store is unavailable.',
      );
    } on Object {
      return A2ASecretUnavailable(
        referenceId: referenceId,
        reason: 'The secure secret store could not be read.',
      );
    }
  }

  /// Stores [secret] under [referenceId]. Returns `false` on store failure.
  Future<bool> saveSecret(String referenceId, String secret) async {
    if (referenceId.isEmpty || secret.isEmpty) return false;
    try {
      await _store.write(_keyFor(referenceId), secret);
      return true;
    } on Object {
      return false;
    }
  }

  /// Removes the secret for [referenceId]. Returns `false` on store failure.
  Future<bool> removeSecret(String referenceId) async {
    if (referenceId.isEmpty) return false;
    try {
      await _store.delete(_keyFor(referenceId));
      return true;
    } on Object {
      return false;
    }
  }

  String _keyFor(String referenceId) => '$keyPrefix$referenceId';
}
