import 'package:medbat/core/a2a/a2a_protocol.dart' as a2a;

/// MedBat-owned, transport-agnostic view of an A2A task lifecycle.
enum A2ADelegationState {
  submitted,
  working,
  inputRequired,
  authRequired,
  completed,
  failed,
  canceled,
  rejected,
  unknown;

  /// True when no further progress is expected without a new request.
  bool get isTerminal =>
      this == A2ADelegationState.completed ||
      this == A2ADelegationState.failed ||
      this == A2ADelegationState.canceled ||
      this == A2ADelegationState.rejected;

  /// True while the remote Agent is expected to continue working on its own.
  bool get isOngoing =>
      this == A2ADelegationState.submitted ||
      this == A2ADelegationState.working;

  /// True when the caller must provide input or complete authorization.
  bool get requiresContinuation =>
      this == A2ADelegationState.inputRequired ||
      this == A2ADelegationState.authRequired;

  /// Maps an [a2a.TaskState] received from the wire to a MedBat state.
  static A2ADelegationState fromTaskState(a2a.TaskState state) {
    switch (state) {
      case a2a.TaskState.unspecified:
        return A2ADelegationState.unknown;
      case a2a.TaskState.submitted:
        return A2ADelegationState.submitted;
      case a2a.TaskState.working:
        return A2ADelegationState.working;
      case a2a.TaskState.completed:
        return A2ADelegationState.completed;
      case a2a.TaskState.failed:
        return A2ADelegationState.failed;
      case a2a.TaskState.canceled:
        return A2ADelegationState.canceled;
      case a2a.TaskState.inputRequired:
        return A2ADelegationState.inputRequired;
      case a2a.TaskState.rejected:
        return A2ADelegationState.rejected;
      case a2a.TaskState.authRequired:
        return A2ADelegationState.authRequired;
    }
  }
}
