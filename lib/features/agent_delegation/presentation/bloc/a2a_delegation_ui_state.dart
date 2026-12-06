import 'package:medbat/features/agent_delegation/domain/a2a_staged_result.dart';

enum A2ADelegationStatus {
  idle,
  submitting,
  polling,
  inputRequired,
  completed,
  failed,
  canceled,
}

class A2ADelegationUiState {
  const A2ADelegationUiState({
    this.status = A2ADelegationStatus.idle,
    this.taskId,
    this.contextId,
    this.staged,
    this.agentMessage,
    this.message,
    this.errorCode,
    this.isConfirming = false,
    this.isConfirmed = false,
    this.savedResourceCount = 0,
  });

  final A2ADelegationStatus status;
  final String? taskId;
  final String? contextId;

  /// Present only when [status] is [A2ADelegationStatus.completed].
  final A2AStagedResult? staged;

  /// Question/instruction received when the agent needs more input.
  final String? agentMessage;

  /// Sanitized error or status message.
  final String? message;

  final String? errorCode;

  final bool isConfirming;
  final bool isConfirmed;
  final int savedResourceCount;

  bool get isBusy =>
      status == A2ADelegationStatus.submitting ||
      status == A2ADelegationStatus.polling ||
      isConfirming;

  bool get canConfirm =>
      status == A2ADelegationStatus.completed &&
      staged?.canConfirm == true &&
      !isConfirmed &&
      !isConfirming;

  A2ADelegationUiState copyWith({
    A2ADelegationStatus? status,
    String? taskId,
    bool clearTaskId = false,
    String? contextId,
    bool clearContextId = false,
    A2AStagedResult? staged,
    bool clearStaged = false,
    String? agentMessage,
    bool clearAgentMessage = false,
    String? message,
    bool clearMessage = false,
    String? errorCode,
    bool clearErrorCode = false,
    bool? isConfirming,
    bool? isConfirmed,
    int? savedResourceCount,
  }) {
    return A2ADelegationUiState(
      status: status ?? this.status,
      taskId: clearTaskId ? null : (taskId ?? this.taskId),
      contextId: clearContextId ? null : (contextId ?? this.contextId),
      staged: clearStaged ? null : (staged ?? this.staged),
      agentMessage:
          clearAgentMessage ? null : (agentMessage ?? this.agentMessage),
      message: clearMessage ? null : (message ?? this.message),
      errorCode: clearErrorCode ? null : (errorCode ?? this.errorCode),
      isConfirming: isConfirming ?? this.isConfirming,
      isConfirmed: isConfirmed ?? this.isConfirmed,
      savedResourceCount: savedResourceCount ?? this.savedResourceCount,
    );
  }
}
