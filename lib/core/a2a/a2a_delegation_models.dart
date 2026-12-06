import 'dart:math';

import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/a2a/a2a_delegation_state.dart';
import 'package:medbat/core/a2a/a2a_protocol.dart' as a2a;

/// Generates a cryptographically random, unique A2A `messageId`.
///
/// [random] is injectable for deterministic tests; production callers should
/// leave it unset so `Random.secure()` is used.
String generateA2AMessageId({Random? random}) {
  final rng = random ?? Random.secure();
  final buffer = StringBuffer('msg_');
  for (var i = 0; i < 16; i++) {
    buffer.write(rng.nextInt(256).toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}

/// Provider-agnostic delegation request for a single A2A `SendMessage` call.
class A2ADelegationRequest {
  const A2ADelegationRequest({
    required this.agentId,
    required this.text,
    this.contextId,
    this.taskId,
    this.metadata,
  });

  final String agentId;
  final String text;
  final String? contextId;
  final String? taskId;
  final Map<String, dynamic>? metadata;

  /// Validates the request before it reaches the transport.
  A2AConfigurationError? validate() {
    if (agentId.trim().isEmpty) {
      return const A2AConfigurationError(
        'A2A delegation request requires a non-empty Agent id.',
      );
    }
    if (text.trim().isEmpty) {
      return const A2AConfigurationError(
        'A2A delegation request requires non-empty text.',
      );
    }
    return null;
  }

  /// Builds a wire-level [a2a.SendMessageRequest].
  ///
  /// A fresh secure [messageId] is generated unless one is supplied.
  a2a.SendMessageRequest toSendMessageRequest({String? messageId}) {
    final error = validate();
    if (error != null) throw error;
    return a2a.SendMessageRequest(
      message: a2a.Message(
        messageId: messageId ?? generateA2AMessageId(),
        contextId: contextId,
        taskId: taskId,
        role: a2a.Role.user,
        parts: [a2a.Part(content: a2a.TextContent(text))],
        metadata: metadata,
      ),
    );
  }
}

/// MedBat view of a delegation outcome.
class A2ADelegationResult {
  const A2ADelegationResult({
    required this.state,
    this.taskId,
    this.contextId,
    this.message,
    this.artifacts = const [],
    this.metadata,
  });

  final A2ADelegationState state;
  final String? taskId;
  final String? contextId;
  final String? message;
  final List<a2a.Artifact> artifacts;
  final Map<String, dynamic>? metadata;

  /// Builds a result from a remote [a2a.Task] without unchecked casts.
  factory A2ADelegationResult.fromTask(a2a.Task task) {
    return A2ADelegationResult(
      state: A2ADelegationState.fromTaskState(task.status.state),
      taskId: task.id,
      contextId: task.contextId,
      message: _textFromMessage(task.status.message),
      artifacts: List<a2a.Artifact>.unmodifiable(task.artifacts),
      metadata: task.metadata,
    );
  }

  /// Builds a result from a [a2a.SendMessageResponse].
  factory A2ADelegationResult.fromSendMessageResponse(
    a2a.SendMessageResponse response,
  ) {
    switch (response) {
      case a2a.TaskResponse(:final task):
        return A2ADelegationResult.fromTask(task);
      case a2a.MessageResponse(:final message):
        return A2ADelegationResult(
          state: A2ADelegationState.unknown,
          message: _textFromMessage(message),
        );
    }
  }
}

/// Client-side session tracking for an in-flight or completed delegation.
class A2ADelegationSession {
  const A2ADelegationSession({
    required this.agentId,
    required this.messageId,
    this.contextId,
    this.taskId,
    this.state = A2ADelegationState.submitted,
  });

  final String agentId;
  final String messageId;
  final String? contextId;
  final String? taskId;
  final A2ADelegationState state;

  A2ADelegationSession copyWith({
    String? agentId,
    String? messageId,
    String? contextId,
    String? taskId,
    A2ADelegationState? state,
  }) {
    return A2ADelegationSession(
      agentId: agentId ?? this.agentId,
      messageId: messageId ?? this.messageId,
      contextId: contextId ?? this.contextId,
      taskId: taskId ?? this.taskId,
      state: state ?? this.state,
    );
  }
}

String? _textFromMessage(a2a.Message? message) {
  if (message == null) return null;
  final texts = <String>[];
  for (final part in message.parts) {
    final content = part.content;
    if (content is a2a.TextContent) {
      texts.add(content.text);
    }
  }
  if (texts.isEmpty) return null;
  return texts.join('\n');
}
