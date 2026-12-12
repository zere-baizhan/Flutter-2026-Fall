import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/error_view.dart';
import '../../../core/ui/loading_view.dart';
import '../../../core/ui/message_view.dart';
import '../med_task.dart';
import '../rounds_model.dart';
import 'task_tile.dart';

/// The four states of My round.
class RoundList extends StatelessWidget {
  const RoundList({
    super.key,
    required this.onTap,
    required this.onAdd,
    this.selectedId,
  });

  final ValueChanged<MedTask> onTap;
  final VoidCallback onAdd;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<RoundsModel>();
    if (model.loading && model.isEmpty) return const LoadingView();
    if (model.error case final error?) {
      return ErrorView(error: error, onRetry: model.load);
    }
    if (model.isEmpty) {
      return MessageView(
        icon: Icons.assignment_outlined,
        title: 'No doses yet',
        text: 'Add the first dose for a patient on your shift.',
        actionLabel: 'Add a dose',
        onAction: onAdd,
      );
    }
    return Column(
      children: [
        _FilterRow(model: model),
        Expanded(
          child: RefreshIndicator(onRefresh: model.load, child: _tasks(model)),
        ),
      ],
    );
  }

  Widget _tasks(RoundsModel model) {
    final tasks = model.visible;
    if (tasks.isEmpty) {
      return MessageView(
        icon: Icons.filter_alt_off,
        title: 'Nothing here',
        text: 'No dose has this status.',
        actionLabel: 'Show all',
        onAction: () => model.setFilter(null),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88), // room for the add button
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: tasks.length,
      itemBuilder: (context, i) => TaskTile(
        task: tasks[i],
        overdue: tasks[i].isOverdue(model.now()),
        selected: tasks[i].id == selectedId,
        onTap: () => onTap(tasks[i]),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.model});

  final RoundsModel model;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        spacing: 8,
        children: [
          _chip('All', null),
          _chip('Planned (${model.plannedCount})', TaskStatus.planned),
          _chip('Given', TaskStatus.given),
          _chip('Skipped', TaskStatus.skipped),
        ],
      ),
    ),
  );

  Widget _chip(String label, TaskStatus? status) => ChoiceChip(
    label: Text(label),
    selected: model.filter == status,
    onSelected: (_) => model.setFilter(status),
  );
}
