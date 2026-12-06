import 'package:medbat/core/a2a/a2a_exceptions.dart';
import 'package:medbat/core/a2a/a2a_models.dart';

/// Configuration for `SendMessage`.
class SendMessageConfiguration {
  const SendMessageConfiguration({
    this.acceptedOutputModes = const [],
    this.taskPushNotificationConfig,
    this.historyLength,
    this.returnImmediately = false,
  });

  final List<String> acceptedOutputModes;
  final Map<String, dynamic>? taskPushNotificationConfig;
  final int? historyLength;
  final bool returnImmediately;

  Map<String, dynamic> toJson() {
    return {
      if (acceptedOutputModes.isNotEmpty)
        'acceptedOutputModes': acceptedOutputModes,
      if (taskPushNotificationConfig != null)
        'taskPushNotificationConfig': taskPushNotificationConfig,
      if (historyLength != null) 'historyLength': historyLength,
      if (returnImmediately) 'returnImmediately': returnImmediately,
    };
  }

  factory SendMessageConfiguration.fromJson(Map<String, dynamic> json) {
    return SendMessageConfiguration(
      acceptedOutputModes: readList(
        json,
        'acceptedOutputModes',
        (value) => readStringValue(value, 'acceptedOutputModes'),
      ),
      taskPushNotificationConfig: readStruct(
        json,
        'taskPushNotificationConfig',
      ),
      historyLength: readInt(json, 'historyLength'),
      returnImmediately: readBool(json, 'returnImmediately') ?? false,
    );
  }
}

/// `SendMessage` request payload.
class SendMessageRequest {
  const SendMessageRequest({
    this.tenant,
    required this.message,
    this.configuration,
    this.metadata,
  });

  final String? tenant;
  final Message message;
  final SendMessageConfiguration? configuration;
  final Map<String, dynamic>? metadata;

  Map<String, dynamic> toJson() {
    return {
      if (tenant != null) 'tenant': tenant,
      'message': message.toJson(),
      if (configuration != null) 'configuration': configuration!.toJson(),
      if (metadata != null) 'metadata': metadata,
    };
  }

  factory SendMessageRequest.fromJson(Map<String, dynamic> json) {
    return SendMessageRequest(
      tenant: readString(json, 'tenant'),
      message: readRequiredObject(json, 'message', Message.fromJson),
      configuration: readOptionalObject(
        json,
        'configuration',
        SendMessageConfiguration.fromJson,
      ),
      metadata: readStruct(json, 'metadata'),
    );
  }
}

/// `SendMessage` result: either a task or a message.
sealed class SendMessageResponse {
  const SendMessageResponse();

  factory SendMessageResponse.task(Task task) = TaskResponse;
  factory SendMessageResponse.message(Message message) = MessageResponse;

  Map<String, dynamic> toJson();

  factory SendMessageResponse.fromJson(Map<String, dynamic> json) {
    final taskValue = json['task'];
    if (taskValue != null) {
      if (taskValue is! Map) {
        throw A2AProtocolException(
          'Expected Map for "task", got ${taskValue.runtimeType}',
          fieldPath: 'task',
        );
      }
      return TaskResponse(Task.fromJson(ensureStringMap(taskValue)));
    }
    final messageValue = json['message'];
    if (messageValue != null) {
      if (messageValue is! Map) {
        throw A2AProtocolException(
          'Expected Map for "message", got ${messageValue.runtimeType}',
          fieldPath: 'message',
        );
      }
      return MessageResponse(Message.fromJson(ensureStringMap(messageValue)));
    }
    throw A2AProtocolException(
      'SendMessageResponse must contain "task" or "message"',
    );
  }
}

final class TaskResponse extends SendMessageResponse {
  const TaskResponse(this.task);
  final Task task;

  @override
  Map<String, dynamic> toJson() => {'task': task.toJson()};
}

final class MessageResponse extends SendMessageResponse {
  const MessageResponse(this.message);
  final Message message;

  @override
  Map<String, dynamic> toJson() => {'message': message.toJson()};
}

/// `GetTask` request payload.
class GetTaskRequest {
  const GetTaskRequest({this.tenant, required this.id, this.historyLength});

  final String? tenant;
  final String id;
  final int? historyLength;

  Map<String, dynamic> toJson() {
    return {
      if (tenant != null) 'tenant': tenant,
      'id': id,
      if (historyLength != null) 'historyLength': historyLength,
    };
  }

  factory GetTaskRequest.fromJson(Map<String, dynamic> json) {
    return GetTaskRequest(
      tenant: readString(json, 'tenant'),
      id: readRequiredString(json, 'id'),
      historyLength: readInt(json, 'historyLength'),
    );
  }
}

/// `CancelTask` request payload.
class CancelTaskRequest {
  const CancelTaskRequest({this.tenant, required this.id, this.metadata});

  final String? tenant;
  final String id;
  final Map<String, dynamic>? metadata;

  Map<String, dynamic> toJson() {
    return {
      if (tenant != null) 'tenant': tenant,
      'id': id,
      if (metadata != null) 'metadata': metadata,
    };
  }

  factory CancelTaskRequest.fromJson(Map<String, dynamic> json) {
    return CancelTaskRequest(
      tenant: readString(json, 'tenant'),
      id: readRequiredString(json, 'id'),
      metadata: readStruct(json, 'metadata'),
    );
  }
}
