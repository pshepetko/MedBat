import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_message_sanitizer.dart';

void main() {
  test('redacts header credentials', () {
    final message = sanitizeA2ADelegationMessage(
      'Authorization: Bearer abc.def\nCookie: session=1',
    );

    expect(message, isNot(contains('abc.def')));
    expect(message, isNot(contains('session=1')));
    expect(message, contains('[REDACTED]'));
  });

  test('redacts query secrets', () {
    final message = sanitizeA2ADelegationMessage(
      'failed https://host/a2a?token=abc&secret=def',
    );

    expect(message, isNot(contains('token=abc')));
    expect(message, isNot(contains('secret=def')));
  });

  test('redacts email, phone and long identifiers', () {
    final message = sanitizeA2ADelegationMessage(
      'email a@b.com phone +1 555 123 4567 id 123456789',
    );

    expect(message, isNot(contains('a@b.com')));
    expect(message, isNot(contains('555 123 4567')));
    expect(message, isNot(contains('123456789')));
    expect(message, contains('[REDACTED_EMAIL]'));
    expect(message, contains('[REDACTED_PHONE]'));
  });

  test('leaves ordinary text unchanged', () {
    expect(
      sanitizeA2ADelegationMessage('A2A request timed out.'),
      'A2A request timed out.',
    );
  });
}
