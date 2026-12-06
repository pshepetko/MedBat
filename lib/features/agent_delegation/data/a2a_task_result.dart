import 'package:medbat/core/a2a/a2a_delegation_state.dart';
import 'package:medbat/core/a2a/a2a_protocol.dart' as a2a;

/// Normalized result extracted from an A2A [a2a.Task] or [a2a.Message].
class A2ATaskResult {
  const A2ATaskResult({
    required this.state,
    this.taskId,
    this.contextId,
    this.structuredData,
    this.text,
    this.statusMessage,
    this.artifacts = const [],
  });

  final A2ADelegationState state;
  final String? taskId;
  final String? contextId;

  /// Decoded structured JSON (object/array) when the response contained it.
  final Object? structuredData;

  /// Plain text when the response was not structured JSON.
  final String? text;

  /// Text from `status.message` when present.
  final String? statusMessage;

  final List<a2a.Artifact> artifacts;

  bool get hasStructuredData => structuredData != null;

  bool get isSuccess => state == A2ADelegationState.completed;

  /// Safe JSON-object view of [structuredData]; `null` when it is not a map.
  Map<String, dynamic>? get jsonObject {
    final data = structuredData;
    if (data is Map<String, dynamic>) return data;
    if (data is Map) {
      try {
        return Map<String, dynamic>.from(data);
      } on Object {
        return null;
      }
    }
    return null;
  }

  /// Safe JSON-array view of [structuredData]; `null` when it is not a list.
  List<dynamic>? get jsonArray {
    final data = structuredData;
    return data is List ? data : null;
  }
}
