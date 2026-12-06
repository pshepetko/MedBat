import 'package:bloc/bloc.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/a2a/a2a_delegation_state.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_settings_repository.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_data_source.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegator_factory.dart';
import 'package:medbat/features/agent_delegation/data/a2a_task_result.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_message_sanitizer.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_provenance.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_review_repository.dart';
import 'package:medbat/features/agent_delegation/presentation/bloc/a2a_delegation_event.dart';
import 'package:medbat/features/agent_delegation/presentation/bloc/a2a_delegation_ui_state.dart';

/// Orchestrates the A2A delegation lifecycle:
/// idle → submitting → polling → completed/inputRequired/failed/canceled.
///
/// The staged result is never persisted here. Persistence happens only after an
/// explicit [A2ADelegationConfirmed] event.
class A2ADelegationBloc
    extends Bloc<A2ADelegationEvent, A2ADelegationUiState> {
  A2ADelegationBloc(
    this._settingsRepository,
    this._delegatorFactory,
    this._reviewRepository,
    this._pollingPolicy,
  ) : super(const A2ADelegationUiState()) {
    on<A2ADelegationStarted>(_onStarted);
    on<A2ADelegationCancelRequested>(_onCancelRequested);
    on<A2ADelegationConfirmed>(_onConfirmed);
    on<A2ADelegationResetRequested>(_onResetRequested);
  }

  final A2ADelegationSettingsRepository _settingsRepository;
  final A2ADelegatorFactory _delegatorFactory;
  final A2AReviewRepository _reviewRepository;
  final A2APollingPolicy _pollingPolicy;

  int _operationId = 0;
  String? _activeTaskId;
  A2ADelegationDataSource? _activeDelegator;

  bool _isCurrent(int operationId) =>
      !isClosed && operationId == _operationId;

  Future<void> _onStarted(
    A2ADelegationStarted event,
    Emitter<A2ADelegationUiState> emit,
  ) async {
    final operationId = ++_operationId;
    _activeTaskId = null;
    _activeDelegator = null;

    final prompt = event.prompt.trim();
    if (prompt.isEmpty) {
      emit(_failure('Enter a request before delegating.', 'empty_prompt'));
      return;
    }
    if (event.subjectId.trim().isEmpty) {
      emit(
        _failure(
          'Select a patient before delegating.',
          'missing_subject',
        ),
      );
      return;
    }

    emit(const A2ADelegationUiState(status: A2ADelegationStatus.submitting));

    try {
      final settings = await _settingsRepository.load();
      if (!_isCurrent(operationId)) return;

      final validation = settings.validateForDelegation();
      if (validation != null) {
        emit(
          _failure(
            sanitizeA2ADelegationMessage(validation.message),
            'configuration',
          ),
        );
        return;
      }

      final delegator = _delegatorFactory.create(
        configuration: settings.toAgentConfiguration(),
        polling: _pollingPolicy,
      );
      _activeDelegator = delegator;

      final result = await delegator.delegate(
        prompt: prompt,
        contextId: event.contextId,
        onTask: (task) {
          if (!_isCurrent(operationId)) return;
          _activeTaskId = task.id;
          if (state.status == A2ADelegationStatus.submitting) {
            emit(
              state.copyWith(
                status: A2ADelegationStatus.polling,
                taskId: task.id,
                contextId: task.contextId,
              ),
            );
          } else {
            emit(
              state.copyWith(
                taskId: task.id,
                contextId: task.contextId,
              ),
            );
          }
        },
      );
      if (!_isCurrent(operationId)) return;

      _activeTaskId = result.taskId ?? _activeTaskId;
      _emitResult(emit, result, event);
    } on A2ADelegationError catch (error) {
      if (!_isCurrent(operationId)) return;
      emit(
        _failure(
          sanitizeA2ADelegationMessage(error.message),
          error.runtimeType.toString(),
        ),
      );
    } on Object {
      if (!_isCurrent(operationId)) return;
      emit(_failure('A2A delegation failed unexpectedly.', 'unexpected'));
    }
  }

  void _emitResult(
    Emitter<A2ADelegationUiState> emit,
    A2ATaskResult result,
    A2ADelegationStarted event,
  ) {
    switch (result.state) {
      case A2ADelegationState.inputRequired:
      case A2ADelegationState.authRequired:
        emit(
          state.copyWith(
            status: A2ADelegationStatus.inputRequired,
            taskId: result.taskId ?? state.taskId,
            contextId: result.contextId ?? state.contextId,
            agentMessage: result.text ??
                result.statusMessage ??
                'The agent needs more information to continue.',
          ),
        );
        return;
      case A2ADelegationState.canceled:
        emit(
          state.copyWith(
            status: A2ADelegationStatus.canceled,
            message: 'The agent canceled the task.',
          ),
        );
        return;
      case A2ADelegationState.failed:
      case A2ADelegationState.rejected:
        emit(
          _failure(
            sanitizeA2ADelegationMessage(
              result.statusMessage ??
                  result.text ??
                  'The agent reported a failure.',
            ),
            'remote_failure',
          ),
        );
        return;
      case A2ADelegationState.completed:
      case A2ADelegationState.unknown:
        final staged = _reviewRepository.stage(
          structuredData: result.structuredData,
          text: result.text,
          provenance: const A2AProvenance(),
          subjectId: event.subjectId.trim(),
          encounterId: event.encounterId,
        );
        if (!staged.canConfirm) {
          emit(
            _failure(
              'The agent response could not be validated for review.',
              'validation_failed',
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            status: A2ADelegationStatus.completed,
            staged: staged,
            taskId: result.taskId ?? state.taskId,
            contextId: result.contextId ?? state.contextId,
          ),
        );
        return;
      case A2ADelegationState.submitted:
      case A2ADelegationState.working:
        emit(
          _failure(
            'The agent did not reach a terminal state.',
            'protocol',
          ),
        );
        return;
    }
  }

  Future<void> _onCancelRequested(
    A2ADelegationCancelRequested event,
    Emitter<A2ADelegationUiState> emit,
  ) async {
    final operationId = ++_operationId;
    final taskId = _activeTaskId ?? state.taskId;
    final delegator = _activeDelegator;
    _activeTaskId = null;
    _activeDelegator = null;

    String? cancelError;
    if (taskId != null && delegator != null) {
      try {
        await delegator.cancelTask(taskId);
      } on A2ADelegationError catch (error) {
        cancelError = sanitizeA2ADelegationMessage(error.message);
      } on Object {
        cancelError = 'The agent could not confirm cancellation.';
      }
    }

    if (!_isCurrent(operationId)) return;
    emit(
      state.copyWith(
        status: A2ADelegationStatus.canceled,
        message: cancelError ?? 'Delegation canceled.',
        taskId: taskId,
        isConfirming: false,
      ),
    );
  }

  Future<void> _onConfirmed(
    A2ADelegationConfirmed event,
    Emitter<A2ADelegationUiState> emit,
  ) async {
    if (state.isConfirming) return;

    final staged = state.staged;
    if (staged == null || !state.canConfirm) {
      emit(
        _failure(
          'There is no validated staged result to confirm.',
          'not_staged',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isConfirming: true,
        clearMessage: true,
        clearErrorCode: true,
      ),
    );

    try {
      final saved = await _reviewRepository.confirm(staged);
      if (isClosed) return;
      emit(
        state.copyWith(
          isConfirming: false,
          isConfirmed: true,
          savedResourceCount: saved.length,
        ),
      );
    } on A2ADelegationError catch (error) {
      if (isClosed) return;
      emit(
        _failure(
          sanitizeA2ADelegationMessage(error.message),
          'confirm_failed',
        ),
      );
    } on Object {
      if (isClosed) return;
      emit(_failure('The staged result could not be saved.', 'confirm_failed'));
    }
  }

  void _onResetRequested(
    A2ADelegationResetRequested event,
    Emitter<A2ADelegationUiState> emit,
  ) {
    _operationId++;
    _activeTaskId = null;
    _activeDelegator = null;
    emit(const A2ADelegationUiState());
  }

  A2ADelegationUiState _failure(String message, String code) {
    return state.copyWith(
      status: A2ADelegationStatus.failed,
      message: message,
      errorCode: code,
      isConfirming: false,
      clearAgentMessage: true,
    );
  }
}
