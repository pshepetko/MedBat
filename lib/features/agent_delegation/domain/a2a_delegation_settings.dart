import 'package:medbat/core/a2a/a2a_agent_configuration.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';

/// User-configurable A2A delegation settings.
///
/// The token itself is never part of this model; only [tokenConfigured] records
/// whether a token exists in the secure store.
class A2ADelegationSettings {
  const A2ADelegationSettings({
    this.enabled = false,
    this.consentGiven = false,
    this.endpoint,
    this.timeout = defaultTimeout,
    this.allowInsecureLocalhost = false,
    this.tokenConfigured = false,
  });

  static const String agentId = 'external-a2a-agent';
  static const String agentName = 'External A2A Agent';
  static const String tokenReference = 'a2a-agent-token';
  static const Duration defaultTimeout = Duration(seconds: 60);

  /// A2A delegation is off until the user explicitly enables it.
  final bool enabled;

  /// Explicit consent to send delegated data to an external A2A agent.
  ///
  /// This is deliberately separate from `cloud_ai_consent_given`.
  final bool consentGiven;

  final Uri? endpoint;
  final Duration timeout;

  /// Only meaningful for HTTP loopback endpoints used by local test harnesses.
  final bool allowInsecureLocalhost;

  /// True when a token is present in the secure store.
  final bool tokenConfigured;

  bool get canDelegate =>
      enabled && consentGiven && endpoint != null;

  A2ADelegationSettings copyWith({
    bool? enabled,
    bool? consentGiven,
    Uri? endpoint,
    bool clearEndpoint = false,
    Duration? timeout,
    bool? allowInsecureLocalhost,
    bool? tokenConfigured,
  }) {
    return A2ADelegationSettings(
      enabled: enabled ?? this.enabled,
      consentGiven: consentGiven ?? this.consentGiven,
      endpoint: clearEndpoint ? null : (endpoint ?? this.endpoint),
      timeout: timeout ?? this.timeout,
      allowInsecureLocalhost:
          allowInsecureLocalhost ?? this.allowInsecureLocalhost,
      tokenConfigured: tokenConfigured ?? this.tokenConfigured,
    );
  }

  /// Returns a bounded configuration error when delegation is not allowed.
  A2AConfigurationError? validateForDelegation() {
    if (!enabled) {
      return const A2AConfigurationError(
        'A2A delegation is disabled in settings.',
      );
    }
    if (!consentGiven) {
      return const A2AConfigurationError(
        'Explicit consent for external A2A delegation is required.',
      );
    }
    if (endpoint == null) {
      return const A2AConfigurationError(
        'An A2A endpoint must be configured before delegating.',
      );
    }
    if (timeout <= Duration.zero) {
      return const A2AConfigurationError(
        'A2A timeout must be greater than zero.',
      );
    }
    return toAgentConfiguration().validate();
  }

  /// Builds the Block 1 agent configuration for the current settings.
  A2AAgentConfiguration toAgentConfiguration() {
    final configuredEndpoint = endpoint;
    if (configuredEndpoint == null) {
      throw const A2AConfigurationError(
        'An A2A endpoint must be configured before delegating.',
      );
    }
    return A2AAgentConfiguration(
      id: agentId,
      name: agentName,
      endpoint: configuredEndpoint,
      timeout: timeout,
      enabled: enabled,
      allowInsecureLocalhost: allowInsecureLocalhost,
      auth: tokenConfigured
          ? const A2ABearerTokenAuth(secretReference: tokenReference)
          : A2AAuthConfiguration.none,
    );
  }
}
