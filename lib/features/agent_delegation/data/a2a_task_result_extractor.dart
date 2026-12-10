import 'package:medbat/core/a2a/a2a_delegation_state.dart';
import 'package:medbat/core/utils/json_repair.dart';
import 'package:medbat/features/agent_delegation/data/a2a_task_result.dart';
import 'package:medbat/core/a2a/a2a_protocol.dart' as a2a;

/// Extracts structured or textual results from A2A tasks and messages.
///
/// Text is concatenated in wire order across every artifact part and the
/// `status.message` parts, so that both a monolithic reply
/// (`@ryubyte/dsh-a2a`, one block) and a streamed reply split into many small
/// `parts` (`@hanphone/dsh-a2a`, token/letter fragments) reconstruct the same
/// payload. Fragments are joined without extra separators; only the fully
/// assembled string is trimmed and decoded.
///
/// Priority order:
/// 1. explicit structured `data` parts (map/list),
/// 2. JSON decoded from the assembled text fragments,
/// 3. plain text assembled from the text fragments.
class A2ATaskResultExtractor {
  const A2ATaskResultExtractor();

  A2ATaskResult extract(a2a.Task task) {
    final accumulator = _ResultAccumulator();
    for (final artifact in task.artifacts) {
      accumulator.consume(artifact.parts);
    }
    final statusMessage = task.status.message;
    if (statusMessage != null) {
      accumulator.consume(statusMessage.parts);
    }
    accumulator.finish();

    return A2ATaskResult(
      state: A2ADelegationState.fromTaskState(task.status.state),
      taskId: task.id,
      contextId: task.contextId,
      structuredData: accumulator.structured,
      text: accumulator.text,
      statusMessage: _messageText(task.status.message),
      artifacts: List<a2a.Artifact>.unmodifiable(task.artifacts),
    );
  }

  A2ATaskResult fromMessage(a2a.Message message) {
    final accumulator = _ResultAccumulator()..consume(message.parts);
    accumulator.finish();

    return A2ATaskResult(
      state: A2ADelegationState.unknown,
      taskId: message.taskId,
      contextId: message.contextId,
      structuredData: accumulator.structured,
      text: accumulator.text,
      statusMessage: _messageText(message),
    );
  }
}

class _ResultAccumulator {
  final StringBuffer _buffer = StringBuffer();

  /// Structured payload that arrived directly as a map/list (not as a text
  /// fragment). Kept separate so streamed fragments can still be concatenated.
  Object? _direct;

  Object? structured;
  String? text;

  /// Appends text/JSON fragments in order. Explicit `data` maps/lists are
  /// captured directly instead of being concatenated with text fragments.
  void consume(Iterable<a2a.Part> parts) {
    for (final part in parts) {
      final content = part.content;
      if (content is a2a.TextContent) {
        _buffer.write(content.text);
      } else if (content is a2a.DataContent) {
        final data = content.data;
        if (data == null) continue;
        if (data is Map || data is List) {
          _direct ??= data;
        } else if (data is String) {
          // Likely a streamed JSON/text fragment; concatenate with neighbours.
          _buffer.write(data);
        }
      }
    }
  }

  /// Resolves [structured] and [text] once every fragment is consumed.
  ///
  /// Decoding happens exactly once over the assembled payload, so a partial
  /// fragment (e.g. `{`) is never mistaken for the final structured result.
  void finish() {
    final assembled = _buffer.toString();
    final trimmed = assembled.trim();

    Object? fromBuffer;
    if (trimmed.isNotEmpty) {
      final decoded = tryDecodeLenientJson(assembled);
      if (decoded is Map || decoded is List) fromBuffer = decoded;
    }

    structured = _direct ?? fromBuffer;
    // When the assembled text itself is the JSON payload, expose it as
    // structured data instead of a plain-text fragment.
    text = (trimmed.isEmpty || fromBuffer != null) ? null : trimmed;
  }
}

String? _messageText(a2a.Message? message) {
  if (message == null) return null;
  final texts = <String>[];
  for (final part in message.parts) {
    final content = part.content;
    if (content is a2a.TextContent) {
      final trimmed = content.text.trim();
      if (trimmed.isNotEmpty) texts.add(trimmed);
    }
  }
  if (texts.isEmpty) return null;
  return texts.join('\n');
}
