import 'package:medbat/core/a2a/a2a_json_rpc.dart';

/// Transport used by [A2AClient] to send JSON-RPC requests.
abstract class A2ATransport {
  Future<JsonRpcResponse> send(JsonRpcRequest request);
}
