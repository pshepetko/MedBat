import 'package:dio/dio.dart';
import 'package:medbat/core/a2a/a2a_agent_configuration.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/a2a/a2a_secret_resolver.dart';
import 'package:medbat/core/a2a/a2a_transport_auth.dart';
import 'package:medbat/core/a2a/dio_a2a_transport.dart';
import 'package:medbat/core/a2a/a2a_protocol.dart' as a2a;

/// Creates protocol clients for locally declared A2A Agents.
abstract interface class A2AClientFactory {
  a2a.A2AClient create(A2AAgentConfiguration configuration);
}

/// Production factory backed by [DioA2ATransport].
///
/// The supplied [Dio] is the shared application client; per-request options
/// (timeouts, headers) are set on the request without mutating it.
class DefaultA2AClientFactory implements A2AClientFactory {
  const DefaultA2AClientFactory(this._dio, this._secretResolver);

  final Dio _dio;
  final A2ASecretResolver _secretResolver;

  @override
  a2a.A2AClient create(A2AAgentConfiguration configuration) {
    configuration.validateOrThrow();

    final auth = configuration.auth;
    final headerError = a2aAuthHeaderNameError(auth);
    if (headerError != null) {
      throw A2AConfigurationError(
        'Cannot create A2A client for Agent "${configuration.id}": '
        '$headerError.',
      );
    }

    final transport = DioA2ATransport(
      endpoint: configuration.endpoint,
      dio: _dio,
      timeout: configuration.timeout,
      authHeaders: a2aAuthHeadersProvider(
        auth: auth,
        resolver: _secretResolver,
      ),
    );

    return a2a.A2AClient(transport: transport);
  }
}
