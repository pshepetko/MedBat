import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/a2a/a2a_delegation_state.dart';
import 'package:medbat/features/agent_delegation/data/a2a_task_result_extractor.dart';
import 'package:medbat/core/a2a/a2a_protocol.dart' as a2a;

const _extractor = A2ATaskResultExtractor();

a2a.Part _data(Object? data) => a2a.Part(content: a2a.DataContent(data));

a2a.Part _text(String text) => a2a.Part(content: a2a.TextContent(text));

a2a.Artifact _artifact(List<a2a.Part> parts) {
  return a2a.Artifact(artifactId: 'artifact-1', parts: parts);
}

a2a.Task _task({
  a2a.TaskState state = a2a.TaskState.completed,
  List<a2a.Artifact> artifacts = const [],
  a2a.Message? message,
}) {
  return a2a.Task(
    id: 'task-1',
    contextId: 'ctx-1',
    status: a2a.TaskStatus(state: state, message: message),
    artifacts: artifacts,
  );
}

void main() {
  group('A2ATaskResultExtractor.extract', () {
    test('prefers structured data parts over text parts', () {
      final task = _task(
        artifacts: [
          _artifact([
            _text('{"answer":0}'),
            _data({'answer': 42}),
          ]),
        ],
      );

      final result = _extractor.extract(task);

      expect(result.state, A2ADelegationState.completed);
      expect(result.taskId, 'task-1');
      expect(result.contextId, 'ctx-1');
      expect(result.jsonObject, {'answer': 42});
    });

    test('decodes fenced JSON from an artifact text part', () {
      final task = _task(
        artifacts: [
          _artifact([
            _text('```json\n{"answer":7}\n```'),
          ]),
        ],
      );

      final result = _extractor.extract(task);

      expect(result.jsonObject, {'answer': 7});
      expect(result.text, isNull);
    });

    test('keeps plain artifact text when it is not JSON', () {
      final task = _task(
        artifacts: [
          _artifact([_text('plain answer')]),
        ],
      );

      final result = _extractor.extract(task);

      expect(result.structuredData, isNull);
      expect(result.text, 'plain answer');
    });

    test('decodes a DataContent string containing JSON', () {
      final task = _task(
        artifacts: [
          _artifact([_data('{"nested":true}')]),
        ],
      );

      final result = _extractor.extract(task);

      expect(result.jsonObject, {'nested': true});
    });

    test('falls back to status.message parts', () {
      final task = _task(
        state: a2a.TaskState.failed,
        message: a2a.Message(
          messageId: 'm-1',
          role: a2a.Role.agent,
          parts: [_text('remote failure')],
        ),
      );

      final result = _extractor.extract(task);

      expect(result.state, A2ADelegationState.failed);
      expect(result.text, 'remote failure');
      expect(result.statusMessage, 'remote failure');
    });

    test('prefers artifact text before status.message data', () {
      final task = _task(
        artifacts: [
          _artifact([_text('artifact text')]),
        ],
        message: a2a.Message(
          messageId: 'm-1',
          role: a2a.Role.agent,
          parts: [_data({'status': 'ok'})],
        ),
      );

      final result = _extractor.extract(task);

      expect(result.text, 'artifact text');
      expect(result.jsonObject, {'status': 'ok'});
      expect(result.statusMessage, isNull);
    });

    test('maps every terminal and continuation state', () {
      const expected = {
        a2a.TaskState.completed: A2ADelegationState.completed,
        a2a.TaskState.failed: A2ADelegationState.failed,
        a2a.TaskState.canceled: A2ADelegationState.canceled,
        a2a.TaskState.rejected: A2ADelegationState.rejected,
        a2a.TaskState.inputRequired: A2ADelegationState.inputRequired,
        a2a.TaskState.authRequired: A2ADelegationState.authRequired,
        a2a.TaskState.submitted: A2ADelegationState.submitted,
        a2a.TaskState.working: A2ADelegationState.working,
        a2a.TaskState.unspecified: A2ADelegationState.unknown,
      };

      for (final entry in expected.entries) {
        final result = _extractor.extract(_task(state: entry.key));
        expect(result.state, entry.value, reason: entry.key.name);
      }
    });
  });

  group('A2ATaskResultExtractor.fromMessage', () {
    test('extracts structured JSON from status-style message parts', () {
      final message = a2a.Message(
        messageId: 'm-1',
        contextId: 'ctx-9',
        taskId: 'task-9',
        role: a2a.Role.agent,
        parts: [_text('```json\n{"ok":true}\n```')],
      );

      final result = _extractor.fromMessage(message);

      expect(result.state, A2ADelegationState.unknown);
      expect(result.contextId, 'ctx-9');
      expect(result.taskId, 'task-9');
      expect(result.jsonObject, {'ok': true});
    });

    test('keeps plain message text', () {
      final message = a2a.Message(
        messageId: 'm-1',
        role: a2a.Role.agent,
        parts: [_text('just text')],
      );

      final result = _extractor.fromMessage(message);

      expect(result.text, 'just text');
      expect(result.structuredData, isNull);
    });
  });

  test('jsonArray exposes list-shaped structured data', () {
    final task = _task(
      artifacts: [
        _artifact([_data([1, 2, 3])]),
      ],
    );

    final result = _extractor.extract(task);

    expect(result.jsonArray, [1, 2, 3]);
    expect(result.jsonObject, isNull);
  });
}
