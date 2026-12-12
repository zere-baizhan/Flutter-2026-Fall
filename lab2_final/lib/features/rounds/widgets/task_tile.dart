import 'package:flutter/material.dart';

import '../../../core/ui/format.dart';
import '../med_task.dart';
import 'status_badge.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.overdue,
    required this.selected,
    required this.onTap,
  });

  final MedTask task;
  final bool overdue;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    selected: selected,
    isThreeLine: true,
    title: Text('${formatDateTime(task.dueAt)} · ${task.patientName}'),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Room ${task.room} · ${task.drugName} ${task.dose}'),
        StatusBadge(status: task.status, overdue: overdue),
      ],
    ),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}
