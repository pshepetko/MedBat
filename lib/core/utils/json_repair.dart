import 'dart:convert';

/// Shared, scan-independent JSON cleanup and repair helpers.
///
/// The helpers accept arbitrary model output, strip markdown fences, trim
/// surrounding prose, repair common truncation, and parse without unchecked
/// `as` casts. Errors never include raw model content (clinical data must not
/// leak into logs).

final RegExp _fencedBlock = RegExp(
  r'```(?:json|JSON)?\s*([\s\S]*?)\s*```',
);
final RegExp _inlineFence = RegExp(
  r'```(?:json|JSON)?',
  caseSensitive: false,
);

/// Removes markdown code fences from [text].
///
/// When a fenced block is present, its inner content is returned. Otherwise
/// inline fence markers are stripped and the remaining text is trimmed.
String stripMarkdownFences(String text) {
  final match = _fencedBlock.firstMatch(text);
  final fenced = match?.group(1);
  if (fenced != null) return fenced.trim();
  return text.replaceAll(_inlineFence, '').replaceAll('```', '').trim();
}

/// Parses [raw] leniently.
///
/// It strips markdown fences, ignores surrounding prose, and tries each fenced
/// block or the whole text. A complete JSON object/array is decoded directly
/// (trailing prose is dropped); [repairTruncatedJson] is only used as a last
/// resort when no complete value can be decoded.
///
/// Throws [FormatException] (without including any input content) when the
/// input still cannot be parsed.
Object? decodeLenientJson(String raw) {
  for (final candidate in _jsonCandidates(raw)) {
    final decoded = _decodeCandidate(candidate);
    if (decoded != null) return decoded;
  }
  throw const FormatException('Unable to decode JSON from model output.');
}

/// Like [decodeLenientJson] but returns `null` instead of throwing.
Object? tryDecodeLenientJson(String raw) {
  try {
    return decodeLenientJson(raw);
  } on FormatException {
    return null;
  }
}

/// Parses [raw] leniently and returns a JSON object when possible.
Map<String, dynamic>? tryDecodeJsonObject(String raw) {
  final value = tryDecodeLenientJson(raw);
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    try {
      return Map<String, dynamic>.from(value);
    } on Object {
      return null;
    }
  }
  return null;
}

/// Parses [raw] leniently and returns a JSON array when possible.
List<dynamic>? tryDecodeJsonArray(String raw) {
  final value = tryDecodeLenientJson(raw);
  return value is List ? value : null;
}

/// Candidate strings to attempt, in priority order: each fenced block first,
/// then the full text with fence markers removed.
Iterable<String> _jsonCandidates(String raw) sync* {
  for (final match in _fencedBlock.allMatches(raw)) {
    final block = match.group(1)?.trim() ?? '';
    if (block.isNotEmpty) yield block;
  }
  final withoutFences = raw
      .replaceAll(_inlineFence, '')
      .replaceAll('```', '')
      .trim();
  if (withoutFences.isNotEmpty) yield withoutFences;
}

/// Tries every JSON start position (`{` and `[`) within [candidate].
Object? _decodeCandidate(String candidate) {
  final starts = _startIndices(candidate);
  for (final start in starts) {
    final decoded = _decodeSlice(candidate.substring(start));
    if (decoded != null) return decoded;
  }
  return null;
}

List<int> _startIndices(String text) {
  final starts = <int>[];
  final objectStart = text.indexOf('{');
  final arrayStart = text.indexOf('[');
  if (objectStart >= 0) starts.add(objectStart);
  if (arrayStart >= 0) starts.add(arrayStart);
  starts.sort();
  return starts;
}

/// Decodes [slice] (which starts at a `{`/`[`), ignoring trailing prose and
/// repairing truncation only when a direct decode is impossible.
Object? _decodeSlice(String slice) {
  final balanced = _balancedJsonPrefix(slice);
  if (balanced != null) {
    try {
      return jsonDecode(balanced);
    } on FormatException {
      // Balanced but invalid (e.g. prose brackets); fall through to repair.
    }
  }
  try {
    return jsonDecode(slice.trim());
  } on FormatException {
    // Truncated/unbalanced; fall through to repair.
  }
  try {
    return jsonDecode(repairTruncatedJson(slice));
  } on FormatException {
    return null;
  }
}

/// Returns the shortest balanced JSON object/array prefix, or `null` when the
/// slice never closes. Tracks strings/escapes so braces inside strings do not
/// affect nesting.
String? _balancedJsonPrefix(String input) {
  if (input.isEmpty) return null;
  final first = input[0];
  if (first != '{' && first != '[') return null;

  var depth = 0;
  var inString = false;
  var escaped = false;
  for (var i = 0; i < input.length; i++) {
    final char = input[i];
    if (inString) {
      if (escaped) {
        escaped = false;
      } else if (char == '\\') {
        escaped = true;
      } else if (char == '"') {
        inString = false;
      }
      continue;
    }
    if (char == '"') {
      inString = true;
      continue;
    }
    if (char == '{' || char == '[') {
      depth++;
    } else if (char == '}' || char == ']') {
      depth--;
      if (depth == 0) return input.substring(0, i + 1);
      if (depth < 0) return null;
    }
  }
  return null;
}

/// Repairs common truncated JSON forms without throwing.
///
/// If no structurally valid repair is found, a best-effort closed candidate is
/// returned. Callers should still decode defensively.
String repairTruncatedJson(String text) {
  final start = _firstJsonStart(text);
  final candidate = (start >= 0 ? text.substring(start) : text).trim();
  if (candidate.isEmpty) return candidate;
  if (_isValidJson(candidate)) return candidate;

  final closed = _closeOpenContainers(candidate);
  if (closed != null && _isValidJson(closed)) return closed;

  final boundaries = _boundaryPositions(candidate);
  for (final position in boundaries.reversed) {
    final cut = _cutIndexForBoundary(candidate, position);
    if (cut <= 0 || cut >= candidate.length) continue;
    final prefix = candidate.substring(0, cut).trimRight();
    if (prefix.isEmpty) continue;
    final repaired = _closeOpenContainers(prefix);
    if (repaired != null && _isValidJson(repaired)) return repaired;
  }
  return closed ?? candidate;
}

int _firstJsonStart(String text) {
  final objectStart = text.indexOf('{');
  final arrayStart = text.indexOf('[');
  if (objectStart < 0 && arrayStart < 0) return -1;
  if (objectStart < 0) return arrayStart;
  if (arrayStart < 0) return objectStart;
  return objectStart < arrayStart ? objectStart : arrayStart;
}

bool _isValidJson(String value) {
  try {
    jsonDecode(value);
    return true;
  } on FormatException {
    return false;
  }
}

String? _closeOpenContainers(String input) {
  var value = input;
  if (value.trim().isEmpty) return null;

  final stringState = _docStringState(value);
  if (stringState.inString) {
    if (value.endsWith('\\')) {
      value = value.substring(0, value.length - 1);
    }
    value = '$value"';
  }
  value = _stripDanglingTail(value);
  if (value.trim().isEmpty) return null;

  final openContainers = _openContainers(value);
  final buffer = StringBuffer(value);
  for (final open in openContainers.reversed) {
    buffer.write(open == '{' ? '}' : ']');
  }
  return buffer.toString();
}

String _stripDanglingTail(String input) {
  var value = input.trimRight();
  while (value.isNotEmpty) {
    if (value.endsWith(',')) {
      value = value.substring(0, value.length - 1).trimRight();
      continue;
    }
    if (value.endsWith(':')) {
      final before = value.substring(0, value.length - 1).trimRight();
      final lastComma = _lastOutsideString(before, ',');
      if (lastComma >= 0) {
        value = before.substring(0, lastComma).trimRight();
        continue;
      }
      final lastObject = _lastOutsideString(before, '{');
      final lastArray = _lastOutsideString(before, '[');
      final lastOpen = lastObject > lastArray ? lastObject : lastArray;
      value = lastOpen >= 0
          ? before.substring(0, lastOpen + 1)
          : '';
      continue;
    }
    return value;
  }
  return value;
}

List<String> _openContainers(String value) {
  final stack = <String>[];
  var inString = false;
  var escaped = false;
  for (var i = 0; i < value.length; i++) {
    final char = value[i];
    if (escaped) {
      escaped = false;
      continue;
    }
    if (inString && char == '\\') {
      escaped = true;
      continue;
    }
    if (char == '"') {
      inString = !inString;
      continue;
    }
    if (inString) continue;
    if (char == '{' || char == '[') {
      stack.add(char);
    } else if (char == '}' || char == ']') {
      if (stack.isNotEmpty) stack.removeLast();
    }
  }
  return stack;
}

({bool inString, bool escaped}) _docStringState(String value) {
  var inString = false;
  var escaped = false;
  for (var i = 0; i < value.length; i++) {
    final char = value[i];
    if (escaped) {
      escaped = false;
      continue;
    }
    if (inString && char == '\\') {
      escaped = true;
      continue;
    }
    if (char == '"') {
      inString = !inString;
    }
  }
  return (inString: inString, escaped: escaped);
}

List<int> _boundaryPositions(String value) {
  final result = <int>[];
  var inString = false;
  var escaped = false;
  for (var i = 0; i < value.length; i++) {
    final char = value[i];
    if (escaped) {
      escaped = false;
      continue;
    }
    if (inString && char == '\\') {
      escaped = true;
      continue;
    }
    if (char == '"') {
      inString = !inString;
      continue;
    }
    if (inString) continue;
    if (char == ',' ||
        char == '{' ||
        char == '[' ||
        char == '}' ||
        char == ']') {
      result.add(i);
    }
  }
  return result;
}

int _cutIndexForBoundary(String value, int index) {
  final char = value[index];
  if (char == ',' || char == ':') return index;
  return index + 1;
}

int _lastOutsideString(String value, String target) {
  var inString = false;
  var escaped = false;
  var last = -1;
  for (var i = 0; i < value.length; i++) {
    final char = value[i];
    if (escaped) {
      escaped = false;
      continue;
    }
    if (inString && char == '\\') {
      escaped = true;
      continue;
    }
    if (char == '"') {
      inString = !inString;
      continue;
    }
    if (inString) continue;
    if (char == target) last = i;
  }
  return last;
}
