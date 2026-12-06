import 'package:medbat/core/a2a/a2a_agent_configuration.dart';
import 'package:medbat/core/a2a/a2a_client_factory.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_data_source.dart';

/// Creates a per-request delegator from the current user configuration.
abstract interface class A2ADelegatorFactory {
  A2ADelegationDataSource create({
    required A2AAgentConfiguration configuration,
    required A2APollingPolicy polling,
  });
}

class DefaultA2ADelegatorFactory
    implements A2ADelegatorFactory {
  const DefaultA2ADelegatorFactory(this._clientFactory);

  final A2AClientFactory _clientFactory;

  @override
  A2ADelegationDataSource create({
    required A2AAgentConfiguration configuration,
    required A2APollingPolicy polling,
  }) {
    return A2ADelegationDataSource.fromConfiguration(
      clientFactory: _clientFactory,
      configuration: configuration,
      polling: polling,
    );
  }
}
