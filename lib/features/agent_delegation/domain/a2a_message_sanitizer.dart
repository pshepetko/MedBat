import 'package:medbat/core/a2a/a2a_transport_auth.dart';

final RegExp _querySecretPattern = RegExp(
  r'([?&](?:token|secret|api[_-]?key|authorization)=)[^&\s]+',
  caseSensitive: false,
);
final RegExp _emailPattern = RegExp(
  r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}',
);
final RegExp _phonePattern = RegExp(r'\+?\d[\d\s().-]{6,}\d');
final RegExp _longIdPattern = RegExp(r'\b\d{6,}\b');

/// Masks credentials and common PHI before a message is shown in the UI.
///
/// This is defense in depth: A2A errors are already bounded by the transport
/// layer and must never include raw payloads.
String sanitizeA2ADelegationMessage(String message) {
  var sanitized = sanitizeA2ASecrets(message);
  sanitized = sanitized.replaceAllMapped(
    _querySecretPattern,
    (match) => '${match[1]}[REDACTED]',
  );
  sanitized = sanitized.replaceAll(_emailPattern, '[REDACTED_EMAIL]');
  sanitized = sanitized.replaceAll(_phonePattern, '[REDACTED_PHONE]');
  sanitized = sanitized.replaceAll(_longIdPattern, '[REDACTED_ID]');
  return sanitized;
}
