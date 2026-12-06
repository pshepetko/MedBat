import 'dart:convert';

/// Shared, scan-independent JSON cleanup and repair helpers.
///
/// The helpers accept arbitrary model output, strip markdown fences, trim
/// surrounding prose, repair common truncation, and parse without unchecked
/// `as` casts.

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
/// It strips fences, trims text before the first JSON container, tries
/// [jsonDecode], and repairs truncated JSON before a final decode attempt.
/// Throws [FormatException] when the input still cannot be parsed.
Object? decodeLenientJson(String raw) {
  final stripped = stripMarkdownFences(raw);
  if (stripped.isEmpty) {
    throw const FormatException('Empty JSON input.');
  }
  final start = _firstJsonStart(stripped);
  final candidate = (start >= 0 ? stripped.substring(start) : stripped).trim();
  try {
    return jsonDecode(candidate);
  } on FormatException {
    // Fall through to the repair path.
  }
  return jsonDecode(repairTruncatedJson(candidate));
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
    if (inString && char == r'\') {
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
    if (inString && char == r'\') {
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
    if (inString && char == r'\') {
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
    if (inString && char == r'\') {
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
