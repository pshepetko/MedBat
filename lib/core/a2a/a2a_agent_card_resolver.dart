import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:medbat/core/a2a/a2a_agent_configuration.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/a2a/a2a_transport_auth.dart';
import 'package:medbat/core/a2a/dio_a2a_transport.dart';
import 'package:medbat/core/a2a/a2a_protocol.dart' as a2a;

/// Safely fetches and caches an [a2a.AgentCard] for a configured Agent.
///
/// The discovery URL is derived from [baseUrl]. HTTPS is required unless
/// [allowInsecureLocalhost] is set and the host is loopback. Parsed payloads
/// are validated without unchecked casts.
class A2AAgentCardResolver {
  A2AAgentCardResolver({
    required this.baseUrl,
    required Dio dio,
    this.timeout = const Duration(seconds: 30),
    this.allowInsecureLocalhost = false,
    Map<String, String> defaultHeaders = const {},
    this.authHeaders,
  })  : _dio = dio,
        _defaultHeaders = Map<String, String>.unmodifiable(defaultHeaders);

  final Uri baseUrl;
  final Duration timeout;
  final bool allowInsecureLocalhost;
  final Dio _dio;
  final Map<String, String> _defaultHeaders;

  /// Optional lazy provider of auth headers for the discovery request.
  final Future<Map<String, String>> Function()? authHeaders;

  final Map<String, a2a.AgentCard> _cache = {};

  Uri get discoveryUrl {
    return baseUrl.replace(path: a2aAgentCardDiscoveryPath);
  }

  String get _cacheKey => baseUrl.toString();

  /// Returns the cached card when available, otherwise fetches it.
  Future<a2a.AgentCard> resolve() async {
    final cached = _cache[_cacheKey];
    if (cached != null) return cached;
    return refresh();
  }

  /// Always fetches a fresh card and updates the cache.
  Future<a2a.AgentCard> refresh() async {
    final url = discoveryUrl;
    _validateDiscoveryUrl(url);

    final Map<String, String> auth;
    try {
      auth = await authHeaders?.call() ?? const <String, String>{};
    } on A2ADelegationError {
      rethrow;
    } on Object catch (error) {
      throw A2ATransportError(
        'Cannot authenticate AgentCard discovery request: '
        '${sanitizeA2ASecrets(error.toString())}.',
        kind: A2ATransportFailureKind.auth,
      );
    }

    final options = Options(
      method: 'GET',
      responseType: ResponseType.plain,
      receiveTimeout: timeout,
      headers: <String, String>{
        'Accept': 'application/json',
        ..._defaultHeaders,
        ...auth,
      },
    );

    try {
      final response = await _dio
          .getUri(url, options: options)
          .timeout(timeout);
      final card = _parseCard(response.data);
      _cache[_cacheKey] = card;
      return card;
    } on TimeoutException {
      throw const A2ATransportError(
        'AgentCard discovery request timed out.',
        kind: A2ATransportFailureKind.timeout,
      );
    } on DioException catch (error) {
      throw mapDioExceptionToA2ATransportError(error);
    }
  }

  /// Clears the cached card for this Agent.
  void invalidate() {
    _cache.remove(_cacheKey);
  }

  void _validateDiscoveryUrl(Uri url) {
    if (url.host.isEmpty) {
      throw const A2AConfigurationError(
        'AgentCard discovery URL must include a host.',
      );
    }
    if (url.scheme == 'https') return;
    if (url.scheme == 'http' &&
        allowInsecureLocalhost &&
        isLoopbackA2AHost(url.host)) {
      return;
    }
    throw A2AConfigurationError(
      'AgentCard discovery requires HTTPS, got "${url.scheme}".',
    );
  }

  a2a.AgentCard _parseCard(Object? data) {
    try {
      if (data is Map) {
        return a2a.AgentCard.fromJson(Map<String, dynamic>.from(data));
      }
      if (data is String) {
        final decoded = jsonDecode(data);
        if (decoded is! Map) {
          throw const A2AProtocolError(
            'AgentCard must be a JSON object.',
          );
        }
        return a2a.AgentCard.fromJson(Map<String, dynamic>.from(decoded));
      }
      throw const A2AProtocolError(
        'AgentCard response body has an unexpected type.',
      );
    } on FormatException catch (error) {
      throw A2AProtocolError(
        'AgentCard JSON is invalid: ${sanitizeA2ASecrets(error.message)}.',
      );
    } on a2a.A2AProtocolException catch (error) {
      throw A2AProtocolError(sanitizeA2ASecrets(error.message));
    } on A2ADelegationError {
      rethrow;
    } on Object catch (error) {
      throw A2AProtocolError(
        'AgentCard could not be parsed: '
        '${sanitizeA2ASecrets(error.toString())}.',
      );
    }
  }
}
