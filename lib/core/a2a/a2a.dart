/// MedBat client-side A2A protocol foundation.
///
/// This library intentionally contains no server-side A2A implementation,
/// planner/autonomy policy, audit sink, restart reconciler, or interactive
/// AUTH_REQUIRED flow.
library;

export 'a2a_agent_card_resolver.dart';
export 'a2a_agent_configuration.dart';
export 'a2a_client_factory.dart';
export 'a2a_delegation_error.dart';
export 'a2a_delegation_models.dart';
export 'a2a_delegation_state.dart';
export 'a2a_protocol.dart';
export 'a2a_secret_resolver.dart';
export 'a2a_transport_auth.dart';
export 'dio_a2a_transport.dart';
