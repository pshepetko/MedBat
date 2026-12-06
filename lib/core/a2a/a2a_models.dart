import 'dart:convert';

import 'package:medbat/core/a2a/a2a_exceptions.dart';

/// A2A message author role.
enum Role {
  unspecified(0),
  user(1),
  agent(2);

  const Role(this.rawValue);

  final int rawValue;

  static Role fromJson(Object? value) {
    if (value is String) {
      switch (value) {
        case 'ROLE_UNSPECIFIED':
          return Role.unspecified;
        case 'ROLE_USER':
          return Role.user;
        case 'ROLE_AGENT':
          return Role.agent;
        default:
          return Role.unspecified;
      }
    }
    if (value is int) {
      for (final role in Role.values) {
        if (role.rawValue == value) return role;
      }
    }
    return Role.unspecified;
  }

  String toJson() {
    switch (this) {
      case Role.unspecified:
        return 'ROLE_UNSPECIFIED';
      case Role.user:
        return 'ROLE_USER';
      case Role.agent:
        return 'ROLE_AGENT';
    }
  }
}

/// A2A task lifecycle state.
enum TaskState {
  unspecified(0),
  submitted(1),
  working(2),
  completed(3),
  failed(4),
  canceled(5),
  inputRequired(6),
  rejected(7),
  authRequired(8);

  const TaskState(this.rawValue);

  final int rawValue;

  static TaskState fromProtoValue(int value) {
    for (final state in TaskState.values) {
      if (state.rawValue == value) return state;
    }
    return TaskState.unspecified;
  }

  static TaskState fromJson(Object? value) {
    if (value is String) {
      switch (value) {
        case 'TASK_STATE_UNSPECIFIED':
          return TaskState.unspecified;
        case 'TASK_STATE_SUBMITTED':
          return TaskState.submitted;
        case 'TASK_STATE_WORKING':
          return TaskState.working;
        case 'TASK_STATE_COMPLETED':
          return TaskState.completed;
        case 'TASK_STATE_FAILED':
          return TaskState.failed;
        case 'TASK_STATE_CANCELED':
          return TaskState.canceled;
        case 'TASK_STATE_INPUT_REQUIRED':
          return TaskState.inputRequired;
        case 'TASK_STATE_REJECTED':
          return TaskState.rejected;
        case 'TASK_STATE_AUTH_REQUIRED':
          return TaskState.authRequired;
        default:
          return TaskState.unspecified;
      }
    }
    if (value is int) return fromProtoValue(value);
    return TaskState.unspecified;
  }

  String toJson() {
    switch (this) {
      case TaskState.unspecified:
        return 'TASK_STATE_UNSPECIFIED';
      case TaskState.submitted:
        return 'TASK_STATE_SUBMITTED';
      case TaskState.working:
        return 'TASK_STATE_WORKING';
      case TaskState.completed:
        return 'TASK_STATE_COMPLETED';
      case TaskState.failed:
        return 'TASK_STATE_FAILED';
      case TaskState.canceled:
        return 'TASK_STATE_CANCELED';
      case TaskState.inputRequired:
        return 'TASK_STATE_INPUT_REQUIRED';
      case TaskState.rejected:
        return 'TASK_STATE_REJECTED';
      case TaskState.authRequired:
        return 'TASK_STATE_AUTH_REQUIRED';
    }
  }

  bool get isTerminal =>
      this == TaskState.completed ||
      this == TaskState.failed ||
      this == TaskState.canceled ||
      this == TaskState.rejected;

  bool get isInterrupted =>
      this == TaskState.inputRequired || this == TaskState.authRequired;
}

/// A2A part content variants.
sealed class PartContent {
  const PartContent();
}

final class TextContent extends PartContent {
  const TextContent(this.text);
  final String text;
}

final class RawContent extends PartContent {
  const RawContent(this.bytes);
  final List<int> bytes;
}

final class UrlContent extends PartContent {
  const UrlContent(this.url);
  final String url;
}

final class DataContent extends PartContent {
  const DataContent(this.data);
  final Object? data;
}

/// A single A2A message/task part.
class Part {
  const Part({
    required this.content,
    this.metadata,
    this.filename,
    this.mediaType,
  });

  final PartContent content;
  final Map<String, dynamic>? metadata;
  final String? filename;
  final String? mediaType;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    switch (content) {
      case TextContent(:final text):
        json['text'] = text;
      case RawContent(:final bytes):
        json['raw'] = base64Encode(bytes);
      case UrlContent(:final url):
        json['url'] = url;
      case DataContent(:final data):
        json['data'] = data;
    }
    if (metadata != null) json['metadata'] = metadata;
    if (filename != null) json['filename'] = filename;
    if (mediaType != null) json['mediaType'] = mediaType;
    return json;
  }

  factory Part.fromJson(Map<String, dynamic> json) {
    final PartContent content;
    if (json.containsKey('text')) {
      content = TextContent(readStringValue(json['text'], 'text'));
    } else if (json.containsKey('raw')) {
      final raw = readStringValue(json['raw'], 'raw');
      try {
        content = RawContent(base64Decode(raw));
      } on FormatException {
        throw A2AProtocolException(
          'Invalid base64 value for "raw"',
          fieldPath: 'raw',
        );
      }
    } else if (json.containsKey('url')) {
      content = UrlContent(readStringValue(json['url'], 'url'));
    } else if (json.containsKey('data')) {
      content = DataContent(json['data']);
    } else {
      throw A2AProtocolException(
        'Part must contain one of: text, raw, url, data',
      );
    }

    return Part(
      content: content,
      metadata: readStruct(json, 'metadata'),
      filename: readString(json, 'filename'),
      mediaType: readString(json, 'mediaType'),
    );
  }
}

/// An A2A message.
class Message {
  const Message({
    required this.messageId,
    this.contextId,
    this.taskId,
    required this.role,
    required this.parts,
    this.metadata,
    this.extensions = const [],
    this.referenceTaskIds = const [],
  });

  final String messageId;
  final String? contextId;
  final String? taskId;
  final Role role;
  final List<Part> parts;
  final Map<String, dynamic>? metadata;
  final List<String> extensions;
  final List<String> referenceTaskIds;

  Map<String, dynamic> toJson() {
    return {
      'messageId': messageId,
      if (contextId != null) 'contextId': contextId,
      if (taskId != null) 'taskId': taskId,
      'role': role.toJson(),
      'parts': parts.map((part) => part.toJson()).toList(),
      if (metadata != null) 'metadata': metadata,
      if (extensions.isNotEmpty) 'extensions': extensions,
      if (referenceTaskIds.isNotEmpty) 'referenceTaskIds': referenceTaskIds,
    };
  }

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      messageId: readRequiredString(json, 'messageId'),
      contextId: readString(json, 'contextId'),
      taskId: readString(json, 'taskId'),
      role: Role.fromJson(json['role'] ?? 'ROLE_UNSPECIFIED'),
      parts: readRequiredList(
        json,
        'parts',
        (value) => readObjectListItem(value, 'parts', Part.fromJson),
      ),
      metadata: readStruct(json, 'metadata'),
      extensions: readList(
        json,
        'extensions',
        (value) => readStringValue(value, 'extensions'),
      ),
      referenceTaskIds: readList(
        json,
        'referenceTaskIds',
        (value) => readStringValue(value, 'referenceTaskIds'),
      ),
    );
  }
}

/// An A2A artifact produced by a task.
class Artifact {
  const Artifact({
    required this.artifactId,
    this.name,
    this.description,
    required this.parts,
    this.metadata,
    this.extensions = const [],
  });

  final String artifactId;
  final String? name;
  final String? description;
  final List<Part> parts;
  final Map<String, dynamic>? metadata;
  final List<String> extensions;

  Map<String, dynamic> toJson() {
    return {
      'artifactId': artifactId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      'parts': parts.map((part) => part.toJson()).toList(),
      if (metadata != null) 'metadata': metadata,
      if (extensions.isNotEmpty) 'extensions': extensions,
    };
  }

  factory Artifact.fromJson(Map<String, dynamic> json) {
    return Artifact(
      artifactId: readRequiredString(json, 'artifactId'),
      name: readString(json, 'name'),
      description: readString(json, 'description'),
      parts: readRequiredList(
        json,
        'parts',
        (value) => readObjectListItem(value, 'parts', Part.fromJson),
      ),
      metadata: readStruct(json, 'metadata'),
      extensions: readList(
        json,
        'extensions',
        (value) => readStringValue(value, 'extensions'),
      ),
    );
  }
}

/// A2A task status.
class TaskStatus {
  const TaskStatus({required this.state, this.message, this.timestamp});

  final TaskState state;
  final Message? message;
  final String? timestamp;

  Map<String, dynamic> toJson() {
    return {
      'state': state.toJson(),
      if (message != null) 'message': message!.toJson(),
      if (timestamp != null) 'timestamp': timestamp,
    };
  }

  factory TaskStatus.fromJson(Map<String, dynamic> json) {
    final stateValue = resolveKey(json, 'state');
    if (stateValue == null) {
      throw A2AProtocolException(
        'Required field "state" is missing',
        fieldPath: 'state',
      );
    }
    return TaskStatus(
      state: TaskState.fromJson(stateValue),
      message: readOptionalObject(json, 'message', Message.fromJson),
      timestamp: readTimestamp(json, 'timestamp'),
    );
  }
}

/// A2A task.
class Task {
  const Task({
    required this.id,
    this.contextId,
    required this.status,
    this.artifacts = const [],
    this.history = const [],
    this.metadata,
  });

  final String id;
  final String? contextId;
  final TaskStatus status;
  final List<Artifact> artifacts;
  final List<Message> history;
  final Map<String, dynamic>? metadata;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (contextId != null) 'contextId': contextId,
      'status': status.toJson(),
      if (artifacts.isNotEmpty)
        'artifacts': artifacts.map((artifact) => artifact.toJson()).toList(),
      if (history.isNotEmpty)
        'history': history.map((message) => message.toJson()).toList(),
      if (metadata != null) 'metadata': metadata,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: readRequiredString(json, 'id'),
      contextId: readString(json, 'contextId'),
      status: readRequiredObject(json, 'status', TaskStatus.fromJson),
      artifacts: readList(
        json,
        'artifacts',
        (value) => readObjectListItem(value, 'artifacts', Artifact.fromJson),
      ),
      history: readList(
        json,
        'history',
        (value) => readObjectListItem(value, 'history', Message.fromJson),
      ),
      metadata: readStruct(json, 'metadata'),
    );
  }
}

/// Minimal, safely-parsed A2A AgentCard used for discovery.
class AgentCard {
  const AgentCard({
    required this.name,
    this.description = '',
    this.version = '',
    this.raw = const {},
  });

  final String name;
  final String description;
  final String version;
  final Map<String, dynamic> raw;

  Map<String, dynamic> toJson() {
    return {
      ...raw,
      'name': name,
      if (description.isNotEmpty) 'description': description,
      if (version.isNotEmpty) 'version': version,
    };
  }

  factory AgentCard.fromJson(Map<String, dynamic> json) {
    return AgentCard(
      name: readRequiredString(json, 'name'),
      description: readString(json, 'description') ?? '',
      version: readString(json, 'version') ?? '',
      raw: json,
    );
  }
}
