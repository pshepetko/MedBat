import 'package:medbat/core/a2a/a2a_agent_configuration.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/a2a/a2a_secret_resolver.dart';

/// Header names a custom-header auth configuration must never override.
///
/// Transport-owned headers are excluded because the transport controls them.
/// Credential/session headers are excluded to prevent credential confusion.
const Set<String> kReservedA2AAuthHeaderNames = {
  'authorization',
  'proxy-authorization',
  'cookie',
  'set-cookie',
  'content-type',
  'content-length',
  'accept',
  'accept-encoding',
  'host',
  'connection',
  'transfer-encoding',
  'upgrade',
};

/// Valid HTTP field-name token check (RFC 7230 `tchar`).
bool isValidA2AHeaderName(String name) {
  if (name.isEmpty) return false;
  const separators = '()<>@,;:\\"/[]?={} \t';
  for (var i = 0; i < name.length; i++) {
    final code = name.codeUnitAt(i);
    if (code < 0x21 || code > 0x7e) return false;
    if (separators.contains(name[i])) return false;
  }
  return true;
}

/// Returns a bounded error when [auth] declares an unsafe custom header name,
/// or `null` when the auth header configuration is acceptable.
String? a2aAuthHeaderNameError(A2AAuthConfiguration auth) {
  if (auth is! A2AHeaderAuth) return null;
  if (!isValidA2AHeaderName(auth.headerName)) {
    return 'custom auth header name is not a valid HTTP token';
  }
  if (kReservedA2AAuthHeaderNames.contains(auth.headerName.toLowerCase())) {
    return 'custom auth header name "${auth.headerName}" is reserved';
  }
  return null;
}

/// Builds the outgoing header map for already-resolved [value].
Map<String, String> buildA2AAuthHeaders(
  A2AAuthConfiguration auth,
  String value,
) {
  final headerError = a2aAuthHeaderNameError(auth);
  if (headerError != null) {
    throw A2ATransportError(
      'Cannot authenticate A2A request: $headerError.',
      kind: A2ATransportFailureKind.auth,
    );
  }
  return switch (auth) {
    A2ANoAuth() => const <String, String>{},
    A2ABearerTokenAuth() => {'Authorization': 'Bearer $value'},
    A2AHeaderAuth(:final headerName) => {headerName: value},
  };
}

/// Builds a lazy auth-header provider for a trusted local [auth] config.
///
/// The returned closure must be awaited immediately before dispatch. Secret
/// resolution failures abort the request before any network activity.
Future<Map<String, String>> Function() a2aAuthHeadersProvider({
  required A2AAuthConfiguration auth,
  required A2ASecretResolver resolver,
}) {
  final reference = configuredA2ASecretReference(auth);

  return () async {
    if (reference == null) {
      // No auth: never invoke the resolver.
      return const <String, String>{};
    }
    final headerError = a2aAuthHeaderNameError(auth);
    if (headerError != null) {
      throw A2ATransportError(
        'Cannot authenticate A2A request: $headerError.',
        kind: A2ATransportFailureKind.auth,
      );
    }

    final result = await resolver.resolve(reference);
    return switch (result) {
      A2ASecretResolved(:final value) when value.isNotEmpty =>
        buildA2AAuthHeaders(auth, value),
      A2ASecretResolved() => throw _authFailure(
          'resolved secret is empty',
          reference,
        ),
      A2ASecretMissing(:final referenceId) =>
        throw _authFailure('secret missing', referenceId),
      A2ASecretUnavailable(:final referenceId) =>
        throw _authFailure('secret source unavailable', referenceId),
      A2ASecretUnsupported(:final referenceId) =>
        throw _authFailure('secret source unsupported', referenceId),
    };
  };
}

A2ATransportError _authFailure(String category, String referenceId) {
  // referenceId is the non-sensitive opaque configuration identifier. The
  // resolved secret value is never included.
  return A2ATransportError(
    'Cannot authenticate A2A request (${sanitizeA2ASecrets(category)}; '
    'reference "${sanitizeA2ASecrets(referenceId)}") before network dispatch.',
    kind: A2ATransportFailureKind.auth,
  );
}

/// Redacts credential-bearing fragments from a bounded message.
///
/// This is a defense-in-depth helper for messages that may echo headers or
/// tokens from third-party exceptions. It never logs the original message.
String sanitizeA2ASecrets(String message) {
  var sanitized = message;
  const headerPatterns = [
    'authorization',
    'proxy-authorization',
    'cookie',
    'set-cookie',
    'x-api-key',
  ];
  for (final header in headerPatterns) {
    final pattern = RegExp(
      '($header\\s*[:=]\\s*)[^,\\r\\n]+',
      caseSensitive: false,
    );
    sanitized = sanitized.replaceAllMapped(
      pattern,
      (match) => '${match[1]}[REDACTED]',
    );
  }
  final bearerPattern = RegExp(
    r'(bearer\s+)[A-Za-z0-9\-._~+/]+=*',
    caseSensitive: false,
  );
  sanitized = sanitized.replaceAllMapped(
    bearerPattern,
    (match) => '${match[1]}[REDACTED]',
  );
  return sanitized;
}
