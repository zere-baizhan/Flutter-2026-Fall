import 'package:flutter/material.dart';

import '../med_task.dart';

/// Icon and word, never colour alone.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, required this.overdue});

  final TaskStatus status;
  final bool overdue;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final (icon, label, color) = switch (status) {
      TaskStatus.planned when overdue => (
        Icons.warning_amber,
        'Overdue',
        c.error,
      ),
      TaskStatus.planned => (Icons.schedule, 'Planned', c.primary),
      TaskStatus.given => (Icons.check_circle, 'Given', c.tertiary),
      TaskStatus.skipped => (Icons.block, 'Skipped', c.outline),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(label, style: TextStyle(color: color)),
        ),
      ],
    );
  }
}
