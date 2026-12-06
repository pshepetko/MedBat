import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/a2a/a2a_delegation_state.dart';
import 'package:medbat/core/a2a/a2a_protocol.dart' as a2a;

void main() {
  group('A2ADelegationState getters', () {
    test('terminal states', () {
      const terminal = {
        A2ADelegationState.completed,
        A2ADelegationState.failed,
        A2ADelegationState.canceled,
        A2ADelegationState.rejected,
      };
      for (final state in A2ADelegationState.values) {
        expect(state.isTerminal, terminal.contains(state), reason: state.name);
      }
    });

    test('ongoing states', () {
      const ongoing = {
        A2ADelegationState.submitted,
        A2ADelegationState.working,
      };
      for (final state in A2ADelegationState.values) {
        expect(state.isOngoing, ongoing.contains(state), reason: state.name);
      }
    });

    test('continuation states', () {
      const continuation = {
        A2ADelegationState.inputRequired,
        A2ADelegationState.authRequired,
      };
      for (final state in A2ADelegationState.values) {
        expect(
          state.requiresContinuation,
          continuation.contains(state),
          reason: state.name,
        );
      }
    });
  });

  group('A2ADelegationState.fromTaskState', () {
    const expected = {
      a2a.TaskState.unspecified: A2ADelegationState.unknown,
      a2a.TaskState.submitted: A2ADelegationState.submitted,
      a2a.TaskState.working: A2ADelegationState.working,
      a2a.TaskState.completed: A2ADelegationState.completed,
      a2a.TaskState.failed: A2ADelegationState.failed,
      a2a.TaskState.canceled: A2ADelegationState.canceled,
      a2a.TaskState.inputRequired: A2ADelegationState.inputRequired,
      a2a.TaskState.rejected: A2ADelegationState.rejected,
      a2a.TaskState.authRequired: A2ADelegationState.authRequired,
    };

    test('maps every protocol state', () {
      for (final entry in expected.entries) {
        expect(
          A2ADelegationState.fromTaskState(entry.key),
          entry.value,
          reason: entry.key.name,
        );
      }
    });
  });
}
