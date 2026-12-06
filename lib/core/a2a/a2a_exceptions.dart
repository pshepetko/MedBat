import 'dart:convert';

/// Raised when an A2A payload cannot be parsed into a valid protocol model.
class A2AProtocolException implements Exception {
  A2AProtocolException(this.message, {this.fieldPath});

  final String message;
  final String? fieldPath;

  @override
  String toString() {
    if (fieldPath != null) {
      return 'A2AProtocolException: $message (field: $fieldPath)';
    }
    return 'A2AProtocolException: $message';
  }
}

Map<String, dynamic> parseJsonMap(String source) {
  final decoded = jsonDecode(source);
  return ensureStringMap(decoded);
}

/// Safely converts a decoded JSON object to `Map<String, dynamic>`.
Map<String, dynamic> ensureStringMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    try {
      return Map<String, dynamic>.from(value);
    } on Object {
      throw A2AProtocolException(
        'Expected a Map with String keys, got ${value.runtimeType}',
      );
    }
  }
  throw A2AProtocolException(
    'Expected a Map, got ${value.runtimeType}',
  );
}

String? readString(Map<String, dynamic> json, String key) {
  final value = resolveKey(json, key);
  if (value == null) return null;
  if (value is! String) {
    throw A2AProtocolException(
      'Expected String for "$key", got ${value.runtimeType}',
      fieldPath: key,
    );
  }
  return value;
}

String readRequiredString(Map<String, dynamic> json, String key) {
  final value = readString(json, key);
  if (value == null) {
    throw A2AProtocolException(
      'Required field "$key" is missing',
      fieldPath: key,
    );
  }
  return value;
}

String readStringValue(Object? value, String field) {
  if (value is String) return value;
  throw A2AProtocolException(
    'Expected String for "$field", got ${value.runtimeType}',
    fieldPath: field,
  );
}

int? readInt(Map<String, dynamic> json, String key) {
  final value = resolveKey(json, key);
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  throw A2AProtocolException(
    'Expected int for "$key", got ${value.runtimeType}',
    fieldPath: key,
  );
}

int readRequiredInt(Map<String, dynamic> json, String key) {
  final value = readInt(json, key);
  if (value == null) {
    throw A2AProtocolException(
      'Required field "$key" is missing',
      fieldPath: key,
    );
  }
  return value;
}

bool? readBool(Map<String, dynamic> json, String key) {
  final value = resolveKey(json, key);
  if (value == null) return null;
  if (value is! bool) {
    throw A2AProtocolException(
      'Expected bool for "$key", got ${value.runtimeType}',
      fieldPath: key,
    );
  }
  return value;
}

List<T> readList<T>(
  Map<String, dynamic> json,
  String key,
  T Function(Object?) converter,
) {
  final value = resolveKey(json, key);
  if (value == null) return <T>[];
  if (value is! List) {
    throw A2AProtocolException(
      'Expected List for "$key", got ${value.runtimeType}',
      fieldPath: key,
    );
  }
  return value.map(converter).toList();
}

List<T> readRequiredList<T>(
  Map<String, dynamic> json,
  String key,
  T Function(Object?) converter,
) {
  final value = resolveKey(json, key);
  if (value == null) {
    throw A2AProtocolException(
      'Required field "$key" is missing',
      fieldPath: key,
    );
  }
  if (value is! List) {
    throw A2AProtocolException(
      'Expected List for "$key", got ${value.runtimeType}',
      fieldPath: key,
    );
  }
  return value.map(converter).toList();
}

T readObjectListItem<T>(
  Object? value,
  String field,
  T Function(Map<String, dynamic>) fromJson,
) {
  if (value is! Map) {
    throw A2AProtocolException(
      'Expected Map in "$field", got ${value.runtimeType}',
      fieldPath: field,
    );
  }
  return fromJson(ensureStringMap(value));
}

Map<String, dynamic>? readMap(Map<String, dynamic> json, String key) {
  final value = resolveKey(json, key);
  if (value == null) return null;
  if (value is! Map) {
    throw A2AProtocolException(
      'Expected Map for "$key", got ${value.runtimeType}',
      fieldPath: key,
    );
  }
  return ensureStringMap(value);
}

T readRequiredObject<T>(
  Map<String, dynamic> json,
  String key,
  T Function(Map<String, dynamic>) fromJson,
) {
  final value = resolveKey(json, key);
  if (value == null) {
    throw A2AProtocolException(
      'Required field "$key" is missing',
      fieldPath: key,
    );
  }
  if (value is! Map) {
    throw A2AProtocolException(
      'Expected Map for "$key", got ${value.runtimeType}',
      fieldPath: key,
    );
  }
  return fromJson(ensureStringMap(value));
}

T? readOptionalObject<T>(
  Map<String, dynamic> json,
  String key,
  T Function(Map<String, dynamic>) fromJson,
) {
  final value = resolveKey(json, key);
  if (value == null) return null;
  if (value is! Map) {
    throw A2AProtocolException(
      'Expected Map for "$key", got ${value.runtimeType}',
      fieldPath: key,
    );
  }
  return fromJson(ensureStringMap(value));
}

Map<String, dynamic>? readStruct(Map<String, dynamic> json, String key) {
  return readMap(json, key);
}

String? readTimestamp(Map<String, dynamic> json, String key) {
  final value = resolveKey(json, key);
  if (value == null) return null;
  if (value is String) return value;
  if (value is Map) {
    final seconds = value['seconds'];
    if (seconds is int) {
      return DateTime.fromMillisecondsSinceEpoch(
        seconds * 1000,
        isUtc: true,
      ).toIso8601String();
    }
  }
  throw A2AProtocolException(
    'Expected timestamp for "$key", got ${value.runtimeType}',
    fieldPath: key,
  );
}

String _camelToSnake(String camel) {
  return camel.replaceAllMapped(
    RegExp(r'[A-Z]'),
    (match) => '_${match[0]!.toLowerCase()}',
  );
}

/// Resolves a camelCase key, falling back to its snake_case form.
dynamic resolveKey(Map<String, dynamic> json, String camelKey) {
  final value = json[camelKey];
  if (value != null) return value;
  final snakeKey = _camelToSnake(camelKey);
  if (snakeKey != camelKey) return json[snakeKey];
  return null;
}
