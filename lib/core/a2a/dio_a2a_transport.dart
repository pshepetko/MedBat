import 'dart:async';

import 'package:dio/dio.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/a2a/a2a_transport_auth.dart';
import 'package:medbat/core/a2a/a2a_protocol.dart' as a2a;

const Set<String> _kTransportManagedHeaders = {
  'content-type',
  'content-length',
  'accept',
  'accept-encoding',
  'host',
  'connection',
  'transfer-encoding',
  'upgrade',
};

/// [a2a.A2ATransport] implementation over an injected [Dio] client.
///
/// Auth headers are resolved lazily immediately before dispatch. All
/// [DioException] variants are mapped to bounded [A2ATransportError] values;
/// raw headers, request bodies, and response bodies are never included.
class DioA2ATransport implements a2a.A2ATransport {
  DioA2ATransport({
    required this.endpoint,
    required Dio dio,
    this.timeout = const Duration(seconds: 30),
    Map<String, String> defaultHeaders = const {},
    this.authHeaders,
  })  : _dio = dio,
        _defaultHeaders = Map<String, String>.unmodifiable(defaultHeaders);

  final Uri endpoint;
  final Duration timeout;
  final Dio _dio;
  final Map<String, String> _defaultHeaders;

  /// Optional lazy provider of auth headers. It is awaited before dispatch.
  final Future<Map<String, String>> Function()? authHeaders;

  static const a2a.JsonRpcCodec _codec = a2a.JsonRpcCodec();

  @override
  Future<a2a.JsonRpcResponse> send(a2a.JsonRpcRequest request) async {
    final body = _codec.encodeRequest(request);

    final Map<String, String> auth;
    try {
      auth = await authHeaders?.call() ?? const <String, String>{};
    } on A2ADelegationError {
      rethrow;
    } on Object catch (error) {
      // Resolution problems must fail closed before any network dispatch.
      throw A2ATransportError(
        'Cannot authenticate A2A request before network dispatch: '
        '${sanitizeA2ASecrets(error.toString())}.',
        kind: A2ATransportFailureKind.auth,
      );
    }

    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    for (final entry in _defaultHeaders.entries) {
      if (!_kTransportManagedHeaders.contains(entry.key.toLowerCase())) {
        headers[entry.key] = entry.value;
      }
    }
    headers.addAll(auth);

    final options = Options(
      method: 'POST',
      headers: headers,
      responseType: ResponseType.plain,
      sendTimeout: timeout,
      receiveTimeout: timeout,
    );

    try {
      final response = await _dio
          .postUri(endpoint, data: body, options: options)
          .timeout(timeout);
      return _decodeResponse(response.data);
    } on TimeoutException {
      throw const A2ATransportError(
        'A2A request timed out.',
        kind: A2ATransportFailureKind.timeout,
      );
    } on DioException catch (error) {
      throw mapDioExceptionToA2ATransportError(error);
    } on a2a.A2AProtocolException catch (error) {
      throw A2AProtocolError(sanitizeA2ASecrets(error.message));
    } on FormatException catch (error) {
      throw A2AProtocolError(sanitizeA2ASecrets(error.message));
    }
  }

  a2a.JsonRpcResponse _decodeResponse(Object? data) {
    try {
      if (data is String) {
        return _codec.decodeResponse(data);
      }
      if (data is Map) {
        return _codec.decodeResponseFromMap(Map<String, dynamic>.from(data));
      }
      throw const A2AProtocolError('Unexpected A2A response body type.');
    } on a2a.A2AProtocolException catch (error) {
      throw A2AProtocolError(sanitizeA2ASecrets(error.message));
    } on A2AProtocolError {
      rethrow;
    } on Object catch (error) {
      throw A2AProtocolError(
        'A2A response could not be parsed: '
        '${sanitizeA2ASecrets(error.toString())}.',
      );
    }
  }
}

/// Maps a [DioException] to a bounded, typed A2A transport error.
A2ATransportError mapDioExceptionToA2ATransportError(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const A2ATransportError(
        'A2A request timed out.',
        kind: A2ATransportFailureKind.timeout,
      );
    case DioExceptionType.badResponse:
      final status = error.response?.statusCode;
      return A2ATransportError(
        'A2A request failed with HTTP status ${status ?? 'unknown'}.',
        kind: A2ATransportFailureKind.httpStatus,
        statusCode: status,
      );
    case DioExceptionType.connectionError:
      return const A2ATransportError(
        'A2A connection failed.',
        kind: A2ATransportFailureKind.network,
      );
    case DioExceptionType.badCertificate:
      return const A2ATransportError(
        'A2A TLS certificate validation failed.',
        kind: A2ATransportFailureKind.network,
      );
    case DioExceptionType.cancel:
      return const A2ATransportError(
        'A2A request was canceled.',
        kind: A2ATransportFailureKind.unknown,
      );
    case DioExceptionType.unknown:
      return A2ATransportError(
        'A2A transport failed: '
        '${sanitizeA2ASecrets(error.message ?? 'unknown error')}.',
        kind: A2ATransportFailureKind.network,
      );
  }
}
