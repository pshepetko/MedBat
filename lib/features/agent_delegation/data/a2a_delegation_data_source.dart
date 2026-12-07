import 'package:medbat/core/a2a/a2a_agent_configuration.dart';
import 'package:medbat/core/a2a/a2a_client_factory.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/a2a/a2a_delegation_models.dart';
import 'package:medbat/core/a2a/a2a_delegation_state.dart';
import 'package:medbat/core/a2a/a2a_transport_auth.dart';
import 'package:medbat/features/agent_delegation/data/a2a_task_result.dart';
import 'package:medbat/features/agent_delegation/data/a2a_task_result_extractor.dart';
import 'package:medbat/core/a2a/a2a_protocol.dart' as a2a;

typedef A2ASleep = Future<void> Function(Duration duration);
typedef A2AClock = DateTime Function();

/// Bounds for `GetTask` polling.
class A2APollingPolicy {
  const A2APollingPolicy({
    this.maxAttempts = 30,
    this.interval = const Duration(seconds: 2),
    this.deadline = const Duration(minutes: 2),
  }) : assert(maxAttempts > 0);

  /// Maximum number of task observations (including the initial SendMessage
  /// task when one is returned).
  final int maxAttempts;

  /// Delay between `GetTask` calls.
  final Duration interval;

  /// Overall polling deadline measured from the start of delegation.
  final Duration deadline;
}

/// Client/data source for delegating work to an external A2A agent.
///
/// It sends a single `SendMessage` with `returnImmediately: true`, polls
/// `GetTask` within bounded attempts/interval/deadline, and supports
/// `CancelTask`. Transport and protocol failures are surfaced as
/// [A2ADelegationError] subtypes.
class A2ADelegationDataSource {
  A2ADelegationDataSource({
    required a2a.A2AClient client,
    A2APollingPolicy polling = const A2APollingPolicy(),
    A2ATaskResultExtractor extractor = const A2ATaskResultExtractor(),
    A2ASleep? sleep,
    A2AClock? clock,
  }) : _client = client,
       _polling = polling,
       _extractor = extractor,
       _sleep = sleep ?? _defaultSleep,
       _clock = clock ?? DateTime.now;

  /// Builds a data source from a configured [A2AClientFactory] and Agent.
  factory A2ADelegationDataSource.fromConfiguration({
    required A2AClientFactory clientFactory,
    required A2AAgentConfiguration configuration,
    A2APollingPolicy polling = const A2APollingPolicy(),
  }) {
    return A2ADelegationDataSource(
      client: clientFactory.create(configuration),
      polling: polling,
    );
  }

  static const String responseInstruction =
      'You are a clinical data extraction agent for MedBat.'
      'Return strictly one valid JSON object and nothing else. Never use markdown fences (```), explanations, or extra text.'
      'Output schema:'
      '- Top-level object with `resources` array containing FHIR R4 `Patient` and `Observation` resources, plus optional metadata (`header`, `institution`, `documentId`, `collection`).'
      'Rules:'
      '1. Convert snake_case field keys into clean human-readable labels for `code.text` and `component[].code.text` by replacing underscores (`_`) with spaces and applying proper capitalization (e.g., `blood_pressure` -> `Blood pressure`, `heart_rate` -> `Heart rate`, `temperature` -> `Temperature`, `hemoglobin_a1c` -> `Hemoglobin A1c`, `total_cholesterol` -> `Total cholesterol`, `assessment_and_notes` -> `Assessment and notes`). Never output raw underscore keys like `blood_pressure` or `heart_rate` in `code.text`. '
      '2. Preserve exact numbers and source `unit` strings (`10⁹/л`, `10¹²/л`, `г/л`, `%`, `мм/год`, `mmHg`, `bpm`, `C`). Never alter values or invent missing units/values.'
      '3. For UCUM (`[http://unitsofmeasure.org](http://unitsofmeasure.org)`) `code`, always use `10*9/L`, `10*12/L`, `g/L`, `%`, `mm/h`, `mm[Hg]`, `/min`, or `Cel` consistently in `valueQuantity` and `referenceRange`. Never output `109/L` or `1012/L`.'
      '4`. Use LOINC (`[http://loinc.org](http://loinc.org)`) only for observation coding/display, never to overwrite document values or units.'
      '5. Link each `Observation` via `subject.reference` (`Patient/<id>`), format dates as ISO `YYYY-MM-DD`, and include `valueQuantity`, `referenceRange`, and `interpretation` when present.';

  final a2a.A2AClient _client;
  final A2APollingPolicy _polling;
  final A2ATaskResultExtractor _extractor;
  final A2ASleep _sleep;
  final A2AClock _clock;

  /// Prepends the structured-JSON instruction to [task].
  String buildPrompt(String task) {
    return '$responseInstruction\n\nTask:\n${task.trim()}';
  }

  /// Sends a delegation request and returns the normalized result.
  ///
  /// If the Agent replies with a task that is not terminal and does not require
  /// continuation, the task is polled until a terminal/continuation state or a
  /// bound is reached.
  Future<A2ATaskResult> delegate({
    required String prompt,
    String? contextId,
    String? taskId,
    Map<String, dynamic>? metadata,
    void Function(a2a.Task task)? onTask,
  }) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) {
      throw const A2AConfigurationError('A2A prompt must not be empty.');
    }
    _validatePolicy();

    final request = a2a.SendMessageRequest(
      message: a2a.Message(
        messageId: generateA2AMessageId(),
        contextId: contextId,
        taskId: taskId,
        role: a2a.Role.user,
        parts: [a2a.Part(content: a2a.TextContent(buildPrompt(trimmed)))],
        metadata: metadata,
      ),
      configuration: const a2a.SendMessageConfiguration(
        returnImmediately: true,
        acceptedOutputModes: ['application/json', 'text/plain'],
      ),
    );

    final response = await _guard(() => _client.sendMessage(request));
    switch (response) {
      case a2a.TaskResponse(:final task):
        final state = A2ADelegationState.fromTaskState(task.status.state);
        if (state.isTerminal || state.requiresContinuation) {
          onTask?.call(task);
          return _extractor.extract(task);
        }
        return _poll(taskId: task.id, initial: task, onTask: onTask);
      case a2a.MessageResponse(:final message):
        return _extractor.fromMessage(message);
    }
  }

  /// Fetches a task once.
  Future<a2a.Task> getTask(String taskId) {
    return _guard(() => _client.getTask(a2a.GetTaskRequest(id: taskId)));
  }

  /// Requests cancellation of [taskId].
  Future<a2a.Task> cancelTask(String taskId) {
    return _guard(() => _client.cancelTask(a2a.CancelTaskRequest(id: taskId)));
  }

  Future<A2ATaskResult> _poll({
    required String taskId,
    a2a.Task? initial,
    void Function(a2a.Task task)? onTask,
  }) async {
    final startedAt = _clock();
    a2a.Task? current = initial;
    var attempt = 0;

    while (attempt < _polling.maxAttempts) {
      if (current == null) {
        if (attempt > 0 && _polling.interval.inMicroseconds > 0) {
          await _sleep(_polling.interval);
        }
        if (_clock().difference(startedAt) >= _polling.deadline) {
          throw const A2ATransportError(
            'A2A task polling deadline exceeded.',
            kind: A2ATransportFailureKind.timeout,
          );
        }
        current = await getTask(taskId);
      }

      attempt++;
      onTask?.call(current);
      final state = A2ADelegationState.fromTaskState(current.status.state);
      if (state.isTerminal || state.requiresContinuation) {
        return _extractor.extract(current);
      }
      if (_clock().difference(startedAt) >= _polling.deadline) {
        throw const A2ATransportError(
          'A2A task polling deadline exceeded.',
          kind: A2ATransportFailureKind.timeout,
        );
      }
      current = null;
    }

    throw A2ATransportError(
      'A2A task polling limit reached (${_polling.maxAttempts} attempts).',
      kind: A2ATransportFailureKind.timeout,
    );
  }

  void _validatePolicy() {
    if (_polling.maxAttempts <= 0 ||
        _polling.interval.inMicroseconds < 0 ||
        _polling.deadline.inMicroseconds <= 0) {
      throw const A2AConfigurationError('Invalid A2A polling policy.');
    }
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on A2ADelegationError {
      rethrow;
    } on a2a.A2ARemoteOperationException catch (error) {
      throw A2ARemoteOperationError(
        code: error.code,
        message: sanitizeA2ASecrets(error.message),
      );
    } on a2a.A2AProtocolException catch (error) {
      throw A2AProtocolError(sanitizeA2ASecrets(error.message));
    } on FormatException catch (error) {
      throw A2AProtocolError(sanitizeA2ASecrets(error.message));
    }
  }

  static Future<void> _defaultSleep(Duration duration) {
    return Future<void>.delayed(duration);
  }
}
