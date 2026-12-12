import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/error_view.dart';
import '../med_task.dart';
import '../photo_store.dart';
import '../round_entry.dart';
import '../rounds_model.dart';
import '../task_detail_model.dart';
import '../task_form_screen.dart';

class TaskActions extends StatelessWidget {
  const TaskActions({super.key, required this.entry, required this.onDeleted});

  final RoundEntry entry;
  final VoidCallback onDeleted;

  MedTask get _task => entry.task;

  /// After any action the dose is read again, so the page shows what the
  /// server has. The screen may be gone by then: hence the mounted check.
  void _finish(BuildContext context, ApiException? error) {
    if (!context.mounted) return;
    if (error != null) showError(context, error);
    context.read<TaskDetailModel>().load();
  }

  Future<void> _give(BuildContext context) async {
    final rounds = context.read<RoundsModel>();
    final yes = await confirm(
      context,
      title: 'Give ${_task.drugName} ${_task.dose}?',
      text:
          '${_task.patientName}, room ${_task.room}.\n\n'
          '${entry.drug == null ? 'The drug warnings could not be loaded. Check the package.' : 'Have you read the warnings?'}',
      action: 'Given',
    );
    if (!yes) return;
    final error = await rounds.setStatus(_task, TaskStatus.given);
    if (context.mounted) _finish(context, error);
  }

  Future<void> _skip(BuildContext context) async {
    final rounds = context.read<RoundsModel>();
    final yes = await confirm(
      context,
      title: 'Skip this dose?',
      text: '${_task.patientName} will not get ${_task.drugName}.',
      action: 'Skip',
    );
    if (!yes) return;
    final error = await rounds.setStatus(_task, TaskStatus.skipped);
    if (context.mounted) _finish(context, error);
  }

  Future<void> _undo(BuildContext context) async {
    final rounds = context.read<RoundsModel>();
    final yes = await confirm(
      context,
      title: 'Back to planned?',
      text: 'Use this only to correct a mistake.',
      action: 'Back to planned',
    );
    if (!yes) return;
    final error = await rounds.setStatus(_task, TaskStatus.planned);
    if (context.mounted) _finish(context, error);
  }

  Future<void> _photo(BuildContext context) async {
    final rounds = context.read<RoundsModel>();
    final String? name;
    try {
      name = await context.read<PhotoStore>().take();
    } on PlatformException {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No camera access. Allow it in the phone settings.'),
        ),
      );
      return;
    }
    if (name == null) return;
    final error = await rounds.save(_task.withPhoto(name));
    if (context.mounted) _finish(context, error);
  }

  Future<void> _edit(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => TaskFormScreen(task: _task)),
    );
    if (context.mounted) _finish(context, null);
  }

  Future<void> _delete(BuildContext context) async {
    final rounds = context.read<RoundsModel>();
    final yes = await confirm(
      context,
      title: 'Delete this dose?',
      text: 'This cannot be undone.',
      action: 'Delete',
    );
    if (!yes) return;
    final error = await rounds.delete(_task.id);
    if (!context.mounted) return;
    error == null ? onDeleted() : _finish(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<RoundsModel, bool>((m) => m.isBusy(_task.id));
    VoidCallback? unlessBusy(Future<void> Function(BuildContext) action) =>
        busy ? null : () => action(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (_task.status == TaskStatus.planned) ...[
          FilledButton.icon(
            onPressed: unlessBusy(_give),
            icon: const Icon(Icons.check),
            label: const Text('Give'),
          ),
          OutlinedButton(
            onPressed: unlessBusy(_skip),
            child: const Text('Skip'),
          ),
          OutlinedButton(
            onPressed: unlessBusy(_edit),
            child: const Text('Edit'),
          ),
        ] else
          OutlinedButton(
            onPressed: unlessBusy(_undo),
            child: const Text('Back to planned'),
          ),
        if (_task.status == TaskStatus.given)
          OutlinedButton.icon(
            onPressed: unlessBusy(_photo),
            icon: const Icon(Icons.photo_camera_outlined),
            label: const Text('Package photo'),
          ),
        TextButton(onPressed: unlessBusy(_delete), child: const Text('Delete')),
      ],
    );
  }
}
