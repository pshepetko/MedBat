import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medbat/core/di/injection.dart';
import 'package:medbat/features/agent_delegation/presentation/bloc/a2a_delegation_bloc.dart';
import 'package:medbat/features/agent_delegation/presentation/bloc/a2a_delegation_event.dart';
import 'package:medbat/features/agent_delegation/presentation/bloc/a2a_delegation_ui_state.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_resource.dart';

/// Launch and review A2A delegation results.
///
/// The staged result is displayed here but is never written to the database
/// until the user presses "Confirm and save".
class A2ADelegationPage extends StatefulWidget {
  const A2ADelegationPage({super.key, this.initialSubjectId = ''});

  final String initialSubjectId;

  static Future<void> show(
    BuildContext context, {
    String initialSubjectId = '',
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<A2ADelegationBloc>(
          create: (_) => getIt<A2ADelegationBloc>(),
          child: A2ADelegationPage(initialSubjectId: initialSubjectId),
        ),
      ),
    );
  }

  @override
  State<A2ADelegationPage> createState() => _A2ADelegationPageState();
}

class _A2ADelegationPageState extends State<A2ADelegationPage> {
  late final TextEditingController _subjectController;
  final _encounterController = TextEditingController();
  final _promptController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _subjectController = TextEditingController(text: widget.initialSubjectId);
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _encounterController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('A2A Delegation'),
      ),
      body: BlocBuilder<A2ADelegationBloc, A2ADelegationUiState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _subjectController,
                decoration: const InputDecoration(
                  labelText: 'Patient subject id',
                  hintText: 'Required before delegating',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _encounterController,
                decoration: const InputDecoration(
                  labelText: 'Encounter id (optional)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _promptController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Request',
                  hintText: 'Ask the agent to return structured data',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: state.isBusy
                        ? null
                        : () {
                            final bloc = context.read<A2ADelegationBloc>();
                            bloc.add(
                              A2ADelegationStarted(
                                prompt: _promptController.text,
                                subjectId: _subjectController.text,
                                encounterId: _clean(
                                  _encounterController.text,
                                ),
                              ),
                            );
                          },
                    icon: const Icon(Icons.send, size: 18),
                    label: const Text('Delegate'),
                  ),
                  OutlinedButton.icon(
                    onPressed: state.isBusy
                        ? () {
                            context.read<A2ADelegationBloc>().add(
                                  const A2ADelegationCancelRequested(),
                                );
                          }
                        : null,
                    icon: const Icon(Icons.stop_circle_outlined, size: 18),
                    label: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () {
                      context.read<A2ADelegationBloc>().add(
                            const A2ADelegationResetRequested(),
                          );
                    },
                    child: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _StatusView(state: state),
            ],
          );
        },
      ),
    );
  }

  static String? _clean(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

class _StatusView extends StatelessWidget {
  const _StatusView({required this.state});

  final A2ADelegationUiState state;

  @override
  Widget build(BuildContext context) {
    switch (state.status) {
      case A2ADelegationStatus.idle:
        return const _InfoCard(
          icon: Icons.info_outline,
          title: 'Ready',
          body: 'Nothing has been sent yet. Configure A2A in settings, then '
              'write a request and delegate.',
        );
      case A2ADelegationStatus.submitting:
      case A2ADelegationStatus.polling:
        return _ProgressCard(
          title: state.status == A2ADelegationStatus.submitting
              ? 'Submitting to the A2A agent'
              : 'Waiting for the A2A agent',
          body: state.taskId == null
              ? 'The request includes an instruction to return structured JSON.'
              : 'Task ${state.taskId} is being processed.',
        );
      case A2ADelegationStatus.inputRequired:
        return _InfoCard(
          icon: Icons.question_answer_outlined,
          title: 'More information required',
          body: state.agentMessage ??
              'The agent needs clarification before it can continue.',
        );
      case A2ADelegationStatus.canceled:
        return _InfoCard(
          icon: Icons.cancel_outlined,
          title: 'Canceled',
          body: state.message ?? 'Delegation canceled.',
        );
      case A2ADelegationStatus.failed:
        return _InfoCard(
          icon: Icons.error_outline,
          title: 'Delegation failed',
          body: state.message ?? 'The delegation could not be completed.',
          error: true,
        );
      case A2ADelegationStatus.completed:
        return _CompletedView(state: state);
    }
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
            const SizedBox(height: 12),
            Text(body, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
    this.error = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = error ? scheme.error : scheme.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  SelectableText(
                    body,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

List<Widget> _mappingFields(
  BuildContext context,
  MappingResource? mapping,
) {
  if (mapping == null) return const [];
  final style = Theme.of(context).textTheme.bodySmall;
  return [
    for (final field in mapping.getFieldDescriptors().values)
      Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(
          '${field.label}: ${field.value.isEmpty ? '-' : field.value}',
          style: style,
        ),
      ),
  ];
}

class _CompletedView extends StatelessWidget {
  const _CompletedView({required this.state});

  final A2ADelegationUiState state;

  @override
  Widget build(BuildContext context) {
    final staged = state.staged;
    if (staged == null) {
      return const _InfoCard(
        icon: Icons.warning_amber_outlined,
        title: 'No staged result',
        body: 'The agent completed without a reviewable result.',
        error: true,
      );
    }

    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Staged result for review',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  state.isConfirmed
                      ? 'Saved ${state.savedResourceCount} resource(s) to the '
                          'isolated A2A source.'
                      : 'Nothing has been saved yet. Review the resources and '
                          'confirm explicitly.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Source: ${staged.provenance.sourceId} '
                  '(${staged.provenance.platformType})',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final mapped in staged.resources)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mapped.resource.displayTitle,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${mapped.resource.fhirType.display} • '
                    'subject ${mapped.resource.subjectId.isEmpty ? '-' : mapped.resource.subjectId}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  ..._mappingFields(context, mapped.mappingResource),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: state.canConfirm
                  ? () {
                      context.read<A2ADelegationBloc>().add(
                            const A2ADelegationConfirmed(),
                          );
                    }
                  : null,
              icon: state.isConfirming
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check, size: 18),
              label: Text(
                state.isConfirmed ? 'Saved' : 'Confirm and save',
              ),
            ),
            OutlinedButton(
              onPressed: state.canConfirm
                  ? () {
                      context.read<A2ADelegationBloc>().add(
                            const A2ADelegationResetRequested(),
                          );
                    }
                  : null,
              child: const Text('Discard'),
            ),
          ],
        ),
      ],
    );
  }
}
