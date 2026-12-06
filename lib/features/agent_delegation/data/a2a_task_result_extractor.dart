import 'package:medbat/core/a2a/a2a_delegation_state.dart';
import 'package:medbat/core/utils/json_repair.dart';
import 'package:medbat/features/agent_delegation/data/a2a_task_result.dart';
import 'package:medbat/core/a2a/a2a_protocol.dart' as a2a;

/// Extracts structured or textual results from A2A tasks and messages.
///
/// Priority order:
/// 1. artifact `data` parts (structured content),
/// 2. artifact `text` parts (JSON is decoded, otherwise kept as text),
/// 3. `status.message` parts (data first, then text).
class A2ATaskResultExtractor {
  const A2ATaskResultExtractor();

  A2ATaskResult extract(a2a.Task task) {
    final artifactParts = <a2a.Part>[
      for (final artifact in task.artifacts) ...artifact.parts,
    ];
    final statusParts = task.status.message?.parts ?? const <a2a.Part>[];

    final accumulator = _ResultAccumulator()
      ..consumeData(artifactParts)
      ..consumeText(artifactParts)
      ..consumeData(statusParts)
      ..consumeText(statusParts);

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
    final accumulator = _ResultAccumulator()
      ..consumeData(message.parts)
      ..consumeText(message.parts);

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
  Object? structured;
  String? text;

  void consumeData(Iterable<a2a.Part> parts) {
    for (final part in parts) {
      final content = part.content;
      if (content is! a2a.DataContent) continue;

      final data = content.data;
      if (data == null) continue;

      if (data is String) {
        final decoded = tryDecodeLenientJson(data);
        if (decoded is Map || decoded is List) {
          structured ??= decoded;
          continue;
        }
        final trimmed = data.trim();
        if (text == null && trimmed.isNotEmpty) {
          text = trimmed;
        }
        continue;
      }

      structured ??= data;
    }
  }

  void consumeText(Iterable<a2a.Part> parts) {
    for (final part in parts) {
      final content = part.content;
      if (content is! a2a.TextContent) continue;

      final trimmed = content.text.trim();
      if (trimmed.isEmpty) continue;

      final decoded = tryDecodeLenientJson(trimmed);
      if (decoded is Map || decoded is List) {
        structured ??= decoded;
      } else {
        text ??= trimmed;
      }
    }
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
