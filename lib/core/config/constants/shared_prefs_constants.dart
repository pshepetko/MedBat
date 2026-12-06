class SharedPrefsConstants {
  SharedPrefsConstants._();

  static const bearerToken = 'bearerToken';
  static const vitalsOrder = 'vitalsOrder';
  static const recordsOrder = 'recordsOrder';
  static const vitalsVisibility = 'vitalsVisibility';
  static const recordsVisibility = 'recordsVisibility';
  static const aiMaxTokens = 'aiMaxTokens';
  static const aiGpuLayers = 'aiGpuLayers';
  static const aiThreads = 'aiThreads';
  static const aiContextSize = 'aiContextSize';
  static const aiSelectedModel = 'aiSelectedModel';
  static const aiUseVision = 'aiUseVision';
  static const aiProviderMode = 'ai_provider_mode';
  static const recognitionMode = 'recognition_mode';
  static const cloudAiConsentGiven = 'cloud_ai_consent_given';
  static const cloudAiModelName = 'cloud_ai_model_name';
  static const cloudFallbackToLocal = 'cloud_fallback_to_local';

  // A2A delegation. Consent is intentionally separate
  // from cloud AI consent. Delegation is disabled by default.
  static const a2aEnabled = 'a2a_enabled';
  static const a2aConsentGiven = 'a2a_consent_given';
  static const a2aEndpoint = 'a2a_endpoint';
  static const a2aTimeoutSeconds = 'a2a_timeout_seconds';
  static const a2aAllowInsecureLocalhost =
      'a2a_allow_insecure_localhost';
  static const regionPreset = 'regionPreset';
  static const countryCode = 'countryCode';
  static const appLocale = 'appLocale';
}
