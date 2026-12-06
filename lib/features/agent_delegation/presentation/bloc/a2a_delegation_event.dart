sealed class A2ADelegationEvent {
  const A2ADelegationEvent();
}

final class A2ADelegationStarted extends A2ADelegationEvent {
  const A2ADelegationStarted({
    required this.prompt,
    required this.subjectId,
    this.encounterId,
    this.contextId,
  });

  final String prompt;
  final String subjectId;
  final String? encounterId;
  final String? contextId;
}

final class A2ADelegationCancelRequested extends A2ADelegationEvent {
  const A2ADelegationCancelRequested();
}

final class A2ADelegationConfirmed extends A2ADelegationEvent {
  const A2ADelegationConfirmed();
}

final class A2ADelegationResetRequested extends A2ADelegationEvent {
  const A2ADelegationResetRequested();
}
