import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/a2a/a2a_secret_resolver.dart';
import 'package:medbat/core/config/constants/shared_prefs_constants.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_settings_repository.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_delegation_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSecretStore implements A2ASecureSecretStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late _FakeSecretStore store;
  late SharedPrefsA2ADelegationSettingsRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    store = _FakeSecretStore();
    repository = SharedPrefsA2ADelegationSettingsRepository(
      prefs,
      SecureStorageA2ASecretResolver(store: store),
    );
  });

  test('loads disabled defaults with no consent and no token', () async {
    final settings = await repository.load();

    expect(settings.enabled, isFalse);
    expect(settings.consentGiven, isFalse);
    expect(settings.endpoint, isNull);
    expect(settings.timeout, A2ADelegationSettings.defaultTimeout);
    expect(settings.allowInsecureLocalhost, isFalse);
    expect(settings.tokenConfigured, isFalse);
    expect(settings.canDelegate, isFalse);
  });

  test('round-trips non-sensitive settings through SharedPreferences', () async {
    await repository.save(
      A2ADelegationSettings(
        enabled: true,
        consentGiven: true,
        endpoint: Uri.parse('https://agent.example.com/a2a'),
        timeout: const Duration(seconds: 15),
        allowInsecureLocalhost: true,
      ),
    );

    final settings = await repository.load();

    expect(settings.enabled, isTrue);
    expect(settings.consentGiven, isTrue);
    expect(settings.endpoint.toString(), 'https://agent.example.com/a2a');
    expect(settings.timeout, const Duration(seconds: 15));
    expect(settings.allowInsecureLocalhost, isTrue);
  });

  test('stores the token only in the secure store', () async {
    expect(await repository.saveToken('secret-token'), isTrue);

    expect(store.values.values, contains('secret-token'));
    final prefsValues =
        prefs.getKeys().map((key) => prefs.get(key)).toList();
    expect(prefsValues, isNot(contains('secret-token')));
    expect(
      prefs.getKeys().any((key) => key.toLowerCase().contains('token')),
      isFalse,
    );

    final settings = await repository.load();
    expect(settings.tokenConfigured, isTrue);

    expect(await repository.clearToken(), isTrue);
    expect(store.values.values, isNot(contains('secret-token')));
    expect((await repository.load()).tokenConfigured, isFalse);
  });

  test('A2A consent is separate from cloud AI consent', () async {
    await repository.save(
      const A2ADelegationSettings(consentGiven: true),
    );

    expect(prefs.getBool(SharedPrefsConstants.a2aConsentGiven), isTrue);
    expect(
      prefs.getBool(SharedPrefsConstants.cloudAiConsentGiven),
      isNull,
    );

    await prefs.setBool(SharedPrefsConstants.cloudAiConsentGiven, true);
    await prefs.remove(SharedPrefsConstants.a2aConsentGiven);

    final settings = await repository.load();
    expect(settings.consentGiven, isFalse);
  });

  test('enabled flag defaults to false in preferences', () async {
    expect(prefs.getBool(SharedPrefsConstants.a2aEnabled), isNull);
    expect((await repository.load()).enabled, isFalse);

    await repository.save(
      const A2ADelegationSettings(enabled: true),
    );
    expect(prefs.getBool(SharedPrefsConstants.a2aEnabled), isTrue);
    expect((await repository.load()).enabled, isTrue);
  });
}
