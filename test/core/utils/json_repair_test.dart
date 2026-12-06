import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/utils/json_repair.dart';

void main() {
  group('stripMarkdownFences', () {
    test('unwraps a json fenced object', () {
      expect(
        stripMarkdownFences('```json\n{"a":1}\n```'),
        '{"a":1}',
      );
    });

    test('unwraps a fenced array', () {
      expect(
        stripMarkdownFences('```json\n[1,2,3]\n```'),
        '[1,2,3]',
      );
    });

    test('leaves plain JSON trimmed', () {
      expect(stripMarkdownFences('  {"a":1}  '), '{"a":1}');
    });
  });

  group('decodeLenientJson', () {
    test('parses fenced JSON surrounded by prose', () {
      final value = tryDecodeJsonObject(
        'Here is the result:\n```json\n{"answer":42}\n```\nDone.',
      );
      expect(value, {'answer': 42});
    });

    test('trims prose before a JSON object', () {
      final value = tryDecodeJsonObject('prefix {"ok": true} suffix');
      expect(value, {'ok': true});
    });

    test('returns null for non-JSON text', () {
      expect(tryDecodeLenientJson('not json at all'), isNull);
      expect(tryDecodeJsonObject('not json at all'), isNull);
      expect(tryDecodeJsonArray('not json at all'), isNull);
    });

    test('parses a JSON array', () {
      expect(tryDecodeJsonArray('[1, "two", {"three": 3}]'), [
        1,
        'two',
        {'three': 3},
      ]);
    });
  });

  group('repairTruncatedJson', () {
    test('closes a truncated string value', () {
      final value = tryDecodeJsonObject('{"a":1,"b":"hello');
      expect(value, {'a': 1, 'b': 'hello'});
    });

    test('closes a truncated nested array', () {
      final value = tryDecodeJsonObject('{"a":{"b":1},"c":[1,2');
      expect(value, {
        'a': {'b': 1},
        'c': [1, 2],
      });
    });

    test('closes a truncated array of objects', () {
      final value = tryDecodeJsonArray('[{"a":1},{"b":2');
      expect(value, hasLength(2));
      expect(value![1], {'b': 2});
    });

    test('drops a dangling key and colon', () {
      final value = tryDecodeJsonObject('{"a":1,"b":');
      expect(value, {'a': 1});
    });

    test('drops a dangling key with no value', () {
      final value = tryDecodeJsonObject('{"a":1,"b"');
      expect(value, {'a': 1});
    });

    test('handles an empty object cut after the key', () {
      final value = tryDecodeJsonObject('{"a":');
      expect(value, isEmpty);
    });

    test('ignores trailing prose after a complete object', () {
      final value = tryDecodeJsonObject('{"a":1} trailing text');
      expect(value, {'a': 1});
    });

    test('removes a trailing comma', () {
      final value = tryDecodeJsonArray('[1,2,');
      expect(value, [1, 2]);
    });

    test('returns text unchanged when no JSON container exists', () {
      expect(repairTruncatedJson('plain text'), 'plain text');
    });
  });
}
