/// Typed, bounded failures for the MedBat A2A delegation layer.
///
/// All messages are safe to surface to application code and logs: they never
/// contain resolved credentials, request headers, or raw response bodies.
sealed class A2ADelegationError implements Exception {
  const A2ADelegationError(this.message);

  /// Bounded, human-readable reason. Never contains secret material.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Configuration or validation failure detected before any network dispatch.
class A2AConfigurationError extends A2ADelegationError {
  const A2AConfigurationError(super.message);
}

/// Structural kind of a transport failure. Never carries response content.
enum A2ATransportFailureKind {
  network,
  timeout,
  httpStatus,
  auth,
  unknown,
}

/// Transport, network, timeout, or HTTP-status failure.
class A2ATransportError extends A2ADelegationError {
  const A2ATransportError(
    super.message, {
    this.kind = A2ATransportFailureKind.unknown,
    this.statusCode,
  });

  final A2ATransportFailureKind kind;

  /// HTTP status for a non-2xx response; `null` for pure transport failures.
  final int? statusCode;
}

/// Protocol or payload-parsing failure.
class A2AProtocolError extends A2ADelegationError {
  const A2AProtocolError(super.message);
}

/// The remote Agent returned a structured JSON-RPC error.
class A2ARemoteOperationError extends A2ADelegationError {
  const A2ARemoteOperationError({
    required this.code,
    required String message,
  }) : super(message);

  final int code;
}

/// A request was blocked locally (for example a missing consent or policy gate).
///
/// This error is produced by MedBat before delegation is attempted and never
/// implies that remote content was trusted.
class A2ADelegationBlockedError extends A2ADelegationError {
  const A2ADelegationBlockedError({
    required this.reason,
    required String message,
  }) : super(message);

  static const consentMissingReason = 'consent_missing';

  /// Bounded, non-sensitive machine-readable reason.
  final String reason;
}
