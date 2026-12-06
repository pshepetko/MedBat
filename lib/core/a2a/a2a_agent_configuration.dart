import 'package:medbat/core/a2a/a2a_delegation_error.dart';

/// Canonical A2A AgentCard discovery path.
const String a2aAgentCardDiscoveryPath = '/.well-known/agent-card.json';

/// True when [endpoint] points at the AgentCard discovery document rather than
/// the JSON-RPC execution endpoint.
bool isAgentCardDiscoveryUrl(Uri endpoint) {
  final path = endpoint.path;
  return path == a2aAgentCardDiscoveryPath ||
      path.endsWith(a2aAgentCardDiscoveryPath);
}

/// True for loopback hosts for which plain HTTP may be explicitly allowed.
bool isLoopbackA2AHost(String host) {
  final normalized = host.toLowerCase();
  return normalized == '127.0.0.1' || normalized == 'localhost';
}

/// Authentication configuration for a trusted, locally declared A2A Agent.
///
/// Secret references are opaque configuration identifiers. They are never used
/// as credential values and never resolved until a request is dispatched.
sealed class A2AAuthConfiguration {
  const A2AAuthConfiguration();

  /// No authentication.
  static const A2AAuthConfiguration none = A2ANoAuth();

  /// Bearer-token authentication backed by [secretReference].
  factory A2AAuthConfiguration.bearerToken({
    required String secretReference,
  }) = A2ABearerTokenAuth;

  /// Custom-header authentication backed by [secretReference].
  factory A2AAuthConfiguration.customHeader({
    required String headerName,
    required String secretReference,
  }) = A2AHeaderAuth;
}

final class A2ANoAuth extends A2AAuthConfiguration {
  const A2ANoAuth();
}

final class A2ABearerTokenAuth extends A2AAuthConfiguration {
  const A2ABearerTokenAuth({required this.secretReference})
      : assert(secretReference != '');

  /// Opaque, non-sensitive reference to a secret in a trusted store.
  final String secretReference;
}

final class A2AHeaderAuth extends A2AAuthConfiguration {
  const A2AHeaderAuth({
    required this.headerName,
    required this.secretReference,
  })  : assert(headerName != ''),
        assert(secretReference != '');

  /// Header name the resolved secret is placed in.
  final String headerName;

  /// Opaque, non-sensitive reference to a secret in a trusted store.
  final String secretReference;
}

/// Locally declared configuration for a remote A2A Agent.
///
/// The endpoint must be HTTPS unless [allowInsecureLocalhost] is explicitly set
/// and the host is loopback. The AgentCard discovery URL is rejected because it
/// is not a JSON-RPC execution endpoint.
class A2AAgentConfiguration {
  const A2AAgentConfiguration({
    required this.id,
    required this.name,
    required this.endpoint,
    this.timeout = const Duration(seconds: 30),
    this.enabled = true,
    this.allowInsecureLocalhost = false,
    this.auth = A2AAuthConfiguration.none,
  });

  final String id;
  final String name;
  final Uri endpoint;
  final Duration timeout;
  final bool enabled;
  final bool allowInsecureLocalhost;
  final A2AAuthConfiguration auth;

  /// Returns a bounded validation error, or `null` when the configuration is
  /// safe to use.
  A2AConfigurationError? validate() {
    if (id.trim().isEmpty) {
      return const A2AConfigurationError('A2A Agent id must not be empty.');
    }
    if (name.trim().isEmpty) {
      return const A2AConfigurationError('A2A Agent name must not be empty.');
    }
    if (timeout <= Duration.zero) {
      return const A2AConfigurationError(
        'A2A Agent timeout must be greater than zero.',
      );
    }
    if (isAgentCardDiscoveryUrl(endpoint)) {
      return const A2AConfigurationError(
        'A2A Agent endpoint must be the JSON-RPC execution endpoint, not the '
        'AgentCard discovery URL.',
      );
    }
    final endpointError = _endpointError(endpoint, allowInsecureLocalhost);
    if (endpointError != null) {
      return A2AConfigurationError(endpointError);
    }
    return null;
  }

  /// Throws [A2AConfigurationError] when [validate] reports a problem.
  void validateOrThrow() {
    final error = validate();
    if (error != null) throw error;
  }

  A2AAgentConfiguration copyWith({
    String? id,
    String? name,
    Uri? endpoint,
    Duration? timeout,
    bool? enabled,
    bool? allowInsecureLocalhost,
    A2AAuthConfiguration? auth,
  }) {
    return A2AAgentConfiguration(
      id: id ?? this.id,
      name: name ?? this.name,
      endpoint: endpoint ?? this.endpoint,
      timeout: timeout ?? this.timeout,
      enabled: enabled ?? this.enabled,
      allowInsecureLocalhost:
          allowInsecureLocalhost ?? this.allowInsecureLocalhost,
      auth: auth ?? this.auth,
    );
  }

  static String? _endpointError(
    Uri endpoint,
    bool allowInsecureLocalhost,
  ) {
    if (endpoint.host.isEmpty) {
      return 'A2A Agent endpoint must include a host.';
    }
    if (endpoint.userInfo.isNotEmpty) {
      return 'A2A Agent endpoint must not embed credentials.';
    }
    switch (endpoint.scheme) {
      case 'https':
        return null;
      case 'http':
        if (!allowInsecureLocalhost) {
          return 'A2A Agent endpoint must use HTTPS unless '
              'allowInsecureLocalhost is enabled for a loopback host.';
        }
        if (!isLoopbackA2AHost(endpoint.host)) {
          return 'Plain HTTP is only allowed for 127.0.0.1 or localhost.';
        }
        return null;
      default:
        return 'A2A Agent endpoint must use HTTPS.';
    }
  }
}
