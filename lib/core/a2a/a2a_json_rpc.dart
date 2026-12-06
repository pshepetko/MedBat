import 'dart:convert';

import 'package:medbat/core/a2a/a2a_exceptions.dart';

/// JSON-RPC 2.0 request.
class JsonRpcRequest {
  const JsonRpcRequest({
    required this.jsonrpc,
    required this.id,
    required this.method,
    this.params,
  });

  final String jsonrpc;
  final Object id;
  final String method;
  final Map<String, dynamic>? params;

  Map<String, dynamic> toJson() {
    return {
      'jsonrpc': jsonrpc,
      'id': id,
      'method': method,
      if (params != null) 'params': params,
    };
  }

  factory JsonRpcRequest.fromJson(Map<String, dynamic> json) {
    final jsonrpc = readRequiredString(json, 'jsonrpc');
    if (jsonrpc != '2.0') {
      throw A2AProtocolException(
        'Invalid JSON-RPC version: expected "2.0", got "$jsonrpc"',
        fieldPath: 'jsonrpc',
      );
    }

    final id = json['id'];
    if (id == null) {
      throw A2AProtocolException(
        'Required field "id" is missing',
        fieldPath: 'id',
      );
    }
    if (id is! String && id is! num) {
      throw A2AProtocolException(
        'Invalid ID type: expected String or num, got ${id.runtimeType}',
        fieldPath: 'id',
      );
    }

    final method = readRequiredString(json, 'method');
    if (method.isEmpty) {
      throw A2AProtocolException(
        'Required field "method" must not be empty',
        fieldPath: 'method',
      );
    }

    return JsonRpcRequest(
      jsonrpc: jsonrpc,
      id: id,
      method: method,
      params: readMap(json, 'params'),
    );
  }
}

/// JSON-RPC 2.0 response.
sealed class JsonRpcResponse {
  const JsonRpcResponse({required this.jsonrpc, required this.id});

  final String jsonrpc;
  final Object? id;

  Map<String, dynamic> toJson();

  factory JsonRpcResponse.fromJson(Map<String, dynamic> json) {
    final jsonrpc = readRequiredString(json, 'jsonrpc');
    if (jsonrpc != '2.0') {
      throw A2AProtocolException(
        'Invalid JSON-RPC version: expected "2.0", got "$jsonrpc"',
        fieldPath: 'jsonrpc',
      );
    }

    final id = json['id'];
    if (id != null && id is! String && id is! num) {
      throw A2AProtocolException(
        'Invalid ID type: expected String, num, or null, '
        'got ${id.runtimeType}',
        fieldPath: 'id',
      );
    }

    final hasResult = json.containsKey('result');
    final hasError = json.containsKey('error');
    if (hasResult && hasError) {
      throw A2AProtocolException(
        'Response must not contain both "result" and "error"',
      );
    }
    if (!hasResult && !hasError) {
      throw A2AProtocolException(
        'Response must contain either "result" or "error"',
      );
    }

    if (hasResult) {
      return JsonRpcSuccessResponse(
        jsonrpc: jsonrpc,
        id: id,
        result: json['result'],
      );
    }

    final errorValue = json['error'];
    if (errorValue is! Map) {
      throw A2AProtocolException(
        'Expected Map for "error", got ${errorValue.runtimeType}',
        fieldPath: 'error',
      );
    }

    return JsonRpcErrorResponse(
      jsonrpc: jsonrpc,
      id: id,
      error: JsonRpcError.fromJson(ensureStringMap(errorValue)),
    );
  }
}

final class JsonRpcSuccessResponse extends JsonRpcResponse {
  const JsonRpcSuccessResponse({
    required super.jsonrpc,
    required super.id,
    required this.result,
  });

  final Object? result;

  @override
  Map<String, dynamic> toJson() {
    return {'jsonrpc': jsonrpc, 'id': id, 'result': result};
  }
}

final class JsonRpcErrorResponse extends JsonRpcResponse {
  const JsonRpcErrorResponse({
    required super.jsonrpc,
    required super.id,
    required this.error,
  });

  final JsonRpcError error;

  @override
  Map<String, dynamic> toJson() {
    return {'jsonrpc': jsonrpc, 'id': id, 'error': error.toJson()};
  }
}

/// JSON-RPC error object.
class JsonRpcError {
  const JsonRpcError({required this.code, required this.message, this.data});

  final int code;
  final String message;
  final Object? data;

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'message': message,
      if (data != null) 'data': data,
    };
  }

  factory JsonRpcError.fromJson(Map<String, dynamic> json) {
    final code = json['code'];
    if (code == null) {
      throw A2AProtocolException(
        'Required field "code" is missing in error object',
        fieldPath: 'error.code',
      );
    }
    final message = readRequiredString(json, 'message');
    if (code is int) {
      return JsonRpcError(code: code, message: message, data: json['data']);
    }
    if (code is num) {
      return JsonRpcError(
        code: code.toInt(),
        message: message,
        data: json['data'],
      );
    }
    throw A2AProtocolException(
      'Expected int for "code" in error object, got ${code.runtimeType}',
      fieldPath: 'error.code',
    );
  }
}

/// Encodes/decodes JSON-RPC 2.0 messages.
class JsonRpcCodec {
  const JsonRpcCodec();

  String encodeRequest(JsonRpcRequest request) {
    return jsonEncode(request.toJson());
  }

  String encodeResponse(JsonRpcResponse response) {
    return jsonEncode(response.toJson());
  }

  JsonRpcRequest decodeRequest(String source) {
    return JsonRpcRequest.fromJson(_decode(source, 'request'));
  }

  JsonRpcResponse decodeResponse(String source) {
    return JsonRpcResponse.fromJson(_decode(source, 'response'));
  }

  JsonRpcRequest decodeRequestFromMap(Map<String, dynamic> json) {
    return JsonRpcRequest.fromJson(json);
  }

  JsonRpcResponse decodeResponseFromMap(Map<String, dynamic> json) {
    return JsonRpcResponse.fromJson(json);
  }

  Map<String, dynamic> _decode(String source, String kind) {
    try {
      return ensureStringMap(jsonDecode(source));
    } on FormatException catch (error) {
      throw A2AProtocolException(
        'Invalid JSON $kind: ${error.message}',
      );
    }
  }
}
