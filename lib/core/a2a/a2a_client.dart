import 'package:medbat/core/a2a/a2a_exceptions.dart';
import 'package:medbat/core/a2a/a2a_json_rpc.dart';
import 'package:medbat/core/a2a/a2a_models.dart';
import 'package:medbat/core/a2a/a2a_requests.dart';
import 'package:medbat/core/a2a/a2a_transport.dart';

/// Error returned by a remote A2A agent as a JSON-RPC error object.
class A2ARemoteOperationException implements Exception {
  A2ARemoteOperationException({
    required this.code,
    required this.message,
    this.data,
  });

  final int code;
  final String message;
  final Object? data;

  @override
  String toString() {
    return 'A2ARemoteOperationException: $message (code: $code)';
  }
}

/// Protocol-agnostic A2A JSON-RPC client.
///
/// Supports `SendMessage`, `GetTask`, and `CancelTask`. It intentionally has
/// no streaming, server-side, planner, or provider-specific behavior.
class A2AClient {
  A2AClient({required A2ATransport transport}) : _transport = transport;

  final A2ATransport _transport;
  int _nextId = 1;

  Future<SendMessageResponse> sendMessage(SendMessageRequest request) async {
    final result = await _sendRequest('SendMessage', request.toJson());
    return SendMessageResponse.fromJson(
      _requireObject(result, 'SendMessage'),
    );
  }

  Future<Task> getTask(GetTaskRequest request) async {
    final result = await _sendRequest('GetTask', request.toJson());
    return Task.fromJson(_requireObject(result, 'GetTask'));
  }

  Future<Task> cancelTask(CancelTaskRequest request) async {
    final result = await _sendRequest('CancelTask', request.toJson());
    return Task.fromJson(_requireObject(result, 'CancelTask'));
  }

  Future<Object?> _sendRequest(
    String method,
    Map<String, dynamic> params,
  ) async {
    final id = _nextId++;
    final request = JsonRpcRequest(
      jsonrpc: '2.0',
      id: id,
      method: method,
      params: params,
    );
    final response = await _transport.send(request);
    return _extractResult(response);
  }

  Object? _extractResult(JsonRpcResponse response) {
    if (response is JsonRpcSuccessResponse) return response.result;
    if (response is JsonRpcErrorResponse) {
      throw A2ARemoteOperationException(
        code: response.error.code,
        message: response.error.message,
        data: response.error.data,
      );
    }
    throw A2AProtocolException('Unexpected response type');
  }

  Map<String, dynamic> _requireObject(Object? result, String method) {
    if (result is! Map) {
      throw A2AProtocolException(
        '$method result must be a JSON object, got ${result.runtimeType}',
      );
    }
    return ensureStringMap(result);
  }
}
