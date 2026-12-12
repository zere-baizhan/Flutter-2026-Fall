import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/error_view.dart';
import '../../core/ui/format.dart';
import '../../core/ui/loading_view.dart';
import '../auth/auth_model.dart';
import '../drugs/drug_repository.dart';
import '../drugs/widgets/drug_facts.dart';
import 'med_task.dart';
import 'round_entry.dart';
import 'rounds_model.dart';
import 'task_detail_model.dart';
import 'task_repository.dart';
import 'widgets/status_badge.dart';
import 'widgets/task_actions.dart';
import 'widgets/task_photo.dart';

/// Phone: a whole screen. Wide layouts show [TaskDetailView] as a pane.
class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Dose')),
    body: SafeArea(
      child: TaskDetailView(id: id, onDeleted: () => Navigator.pop(context)),
    ),
  );
}

class TaskDetailView extends StatelessWidget {
  const TaskDetailView({super.key, required this.id, required this.onDeleted});

  final String id;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => TaskDetailModel(
      context.read<TaskRepository>(),
      context.read<DrugRepository>(),
      id,
      onUnauthorized: context.read<AuthModel>().expire,
    )..load(),
    child: Consumer<TaskDetailModel>(
      builder: (context, model, _) => switch ((model.entry, model.error)) {
        (_, final error?) => ErrorView(error: error, onRetry: model.load),
        (final entry?, _) => _EntryPage(entry: entry, onDeleted: onDeleted),
        _ => const LoadingView(),
      },
    ),
  );
}

class _EntryPage extends StatelessWidget {
  const _EntryPage({required this.entry, required this.onDeleted});

  final RoundEntry entry;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    final task = entry.task;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: [
        _TaskHeader(task: task),
        const SizedBox(height: 16),
        TaskActions(entry: entry, onDeleted: onDeleted),
        if (task.photoPath case final name?) TaskPhoto(name: name),
        const SizedBox(height: 16),
        _DrugPart(entry: entry),
      ],
    );
  }
}

class _TaskHeader extends StatelessWidget {
  const _TaskHeader({required this.task});

  final MedTask task;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = context.read<RoundsModel>().now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(task.patientName, style: theme.textTheme.headlineSmall),
        Text('Room ${task.room}', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(
          '${task.drugName} · ${task.dose}',
          style: theme.textTheme.titleLarge,
        ),
        Text('Due ${formatDateTime(task.dueAt)}'),
        if (task.givenAt case final t?) Text('Given ${formatDateTime(t)}'),
        if (task.note case final note?) Text('Note: $note'),
        const SizedBox(height: 8),
        StatusBadge(status: task.status, overdue: task.isOverdue(now)),
      ],
    );
  }
}

/// The openFDA half. When it fails, the dose above is still readable.
class _DrugPart extends StatelessWidget {
  const _DrugPart({required this.entry});

  final RoundEntry entry;

  @override
  Widget build(BuildContext context) {
    if (entry.drug case final drug?) return DrugFacts(drug: drug);
    final error = entry.drugError;
    if (error == null) return const LoadingView();
    return Card(
      child: ListTile(
        leading: const Icon(Icons.warning_amber),
        title: const Text('Drug warnings are not available'),
        subtitle: Text(describeError(error).title),
        trailing: TextButton(
          onPressed: context.read<TaskDetailModel>().retryDrug,
          child: const Text('Retry'),
        ),
      ),
    );
  }
}
