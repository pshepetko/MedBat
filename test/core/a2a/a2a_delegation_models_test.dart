import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/a2a/a2a_delegation_models.dart';
import 'package:medbat/core/a2a/a2a_delegation_state.dart';
import 'package:medbat/core/a2a/a2a_protocol.dart' as a2a;

void main() {
  group('generateA2AMessageId', () {
    test('produces unique prefixed ids', () {
      final ids = {for (var i = 0; i < 1000; i++) generateA2AMessageId()};
      expect(ids.length, 1000);
      expect(ids.every((id) => id.startsWith('msg_')), isTrue);
    });

    test('is deterministic when a seeded Random is supplied', () {
      expect(
        generateA2AMessageId(random: Random(7)),
        generateA2AMessageId(random: Random(7)),
      );
    });
  });

  group('A2ADelegationRequest', () {
    test('builds a user text SendMessageRequest', () {
      const request = A2ADelegationRequest(
        agentId: 'example-agent',
        text: 'Summarize this',
        contextId: 'ctx-1',
      );

      final wire = request.toSendMessageRequest(messageId: 'msg-fixed');

      expect(wire.message.messageId, 'msg-fixed');
      expect(wire.message.contextId, 'ctx-1');
      expect(wire.message.role, a2a.Role.user);
      expect(wire.message.parts, hasLength(1));
      final content = wire.message.parts.first.content;
      expect(content, isA<a2a.TextContent>());
      expect((content as a2a.TextContent).text, 'Summarize this');
    });

    test('generates a message id when none is supplied', () {
      const request = A2ADelegationRequest(
        agentId: 'example-agent',
        text: 'hello',
      );
      final wire = request.toSendMessageRequest();
      expect(wire.message.messageId, startsWith('msg_'));
    });

    test('rejects empty text', () {
      const request = A2ADelegationRequest(
        agentId: 'example-agent',
        text: '   ',
      );
      expect(request.validate(), isA<A2AConfigurationError>());
      expect(
        () => request.toSendMessageRequest(),
        throwsA(isA<A2AConfigurationError>()),
      );
    });
  });

  group('A2ADelegationResult', () {
    test('maps a Task state and status message', () {
      const task = a2a.Task(
        id: 'task-1',
        contextId: 'ctx-1',
        status: a2a.TaskStatus(
          state: a2a.TaskState.inputRequired,
          message: a2a.Message(
            messageId: 'm-1',
            role: a2a.Role.agent,
            parts: [
              a2a.Part(content: a2a.TextContent('need more info')),
            ],
          ),
        ),
      );

      final result = A2ADelegationResult.fromTask(task);

      expect(result.state, A2ADelegationState.inputRequired);
      expect(result.taskId, 'task-1');
      expect(result.contextId, 'ctx-1');
      expect(result.message, 'need more info');
    });

    test('maps a MessageResponse to an unknown-state result', () {
      const response = a2a.MessageResponse(
        a2a.Message(
          messageId: 'm-2',
          role: a2a.Role.agent,
          parts: [a2a.Part(content: a2a.TextContent('hello back'))],
        ),
      );

      final result = A2ADelegationResult.fromSendMessageResponse(response);

      expect(result.state, A2ADelegationState.unknown);
      expect(result.message, 'hello back');
    });
  });

  test('A2ADelegationSession copyWith updates only requested fields', () {
    const session = A2ADelegationSession(
      agentId: 'example-agent',
      messageId: 'msg-1',
      contextId: 'ctx-1',
      taskId: 'task-1',
    );

    final updated = session.copyWith(state: A2ADelegationState.working);

    expect(updated.agentId, 'example-agent');
    expect(updated.messageId, 'msg-1');
    expect(updated.taskId, 'task-1');
    expect(updated.state, A2ADelegationState.working);
  });
}
