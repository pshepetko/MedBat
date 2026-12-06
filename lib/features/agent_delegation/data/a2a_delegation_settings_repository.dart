import 'package:medbat/core/a2a/a2a_secret_resolver.dart';
import 'package:medbat/core/config/constants/shared_prefs_constants.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_delegation_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists user A2A settings.
///
/// Non-sensitive settings live in [SharedPreferences]. The token is stored only
/// through [SecureStorageA2ASecretResolver] (`flutter_secure_storage`) and is
/// never written to preferences.
abstract interface class A2ADelegationSettingsRepository {
  Future<A2ADelegationSettings> load();

  Future<void> save(A2ADelegationSettings settings);

  Future<bool> saveToken(String token);

  Future<bool> clearToken();
}

class SharedPrefsA2ADelegationSettingsRepository
    implements A2ADelegationSettingsRepository {
  SharedPrefsA2ADelegationSettingsRepository(
    this._prefs,
    this._secretResolver,
  );

  final SharedPreferences _prefs;
  final SecureStorageA2ASecretResolver _secretResolver;

  @override
  Future<A2ADelegationSettings> load() async {
    final endpointRaw = _prefs.getString(SharedPrefsConstants.a2aEndpoint)?.trim();
    final endpoint = (endpointRaw == null || endpointRaw.isEmpty)
        ? null
        : Uri.tryParse(endpointRaw);
    final timeoutSeconds =
        _prefs.getInt(SharedPrefsConstants.a2aTimeoutSeconds) ??
            A2ADelegationSettings.defaultTimeout.inSeconds;

    final tokenResolution = await _secretResolver.resolve(
      A2ADelegationSettings.tokenReference,
    );

    return A2ADelegationSettings(
      enabled: _prefs.getBool(SharedPrefsConstants.a2aEnabled) ?? false,
      consentGiven:
          _prefs.getBool(SharedPrefsConstants.a2aConsentGiven) ?? false,
      endpoint: endpoint,
      timeout: Duration(
        seconds: timeoutSeconds > 0
            ? timeoutSeconds
            : A2ADelegationSettings.defaultTimeout.inSeconds,
      ),
      allowInsecureLocalhost:
          _prefs.getBool(SharedPrefsConstants.a2aAllowInsecureLocalhost) ??
              false,
      tokenConfigured: tokenResolution is A2ASecretResolved,
    );
  }

  @override
  Future<void> save(A2ADelegationSettings settings) async {
    await _prefs.setBool(SharedPrefsConstants.a2aEnabled, settings.enabled);
    await _prefs.setBool(
      SharedPrefsConstants.a2aConsentGiven,
      settings.consentGiven,
    );
    final endpoint = settings.endpoint;
    if (endpoint == null) {
      await _prefs.remove(SharedPrefsConstants.a2aEndpoint);
    } else {
      await _prefs.setString(
        SharedPrefsConstants.a2aEndpoint,
        endpoint.toString(),
      );
    }
    await _prefs.setInt(
      SharedPrefsConstants.a2aTimeoutSeconds,
      settings.timeout.inSeconds,
    );
    await _prefs.setBool(
      SharedPrefsConstants.a2aAllowInsecureLocalhost,
      settings.allowInsecureLocalhost,
    );
  }

  @override
  Future<bool> saveToken(String token) {
    final trimmed = token.trim();
    if (trimmed.isEmpty) return Future<bool>.value(false);
    return _secretResolver.saveSecret(
      A2ADelegationSettings.tokenReference,
      trimmed,
    );
  }

  @override
  Future<bool> clearToken() {
    return _secretResolver.removeSecret(
      A2ADelegationSettings.tokenReference,
    );
  }
}
