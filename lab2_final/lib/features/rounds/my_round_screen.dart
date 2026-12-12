import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/message_view.dart';
import '../settings/settings_model.dart';
import 'med_task.dart';
import 'rounds_model.dart';
import 'task_detail_screen.dart';
import 'task_form_screen.dart';
import 'widgets/round_list.dart';

/// From 600 px the list and the dose sit side by side.
class MyRoundScreen extends StatefulWidget {
  const MyRoundScreen({super.key});

  @override
  State<MyRoundScreen> createState() => _MyRoundScreenState();
}

class _MyRoundScreenState extends State<MyRoundScreen> {
  String? _selectedId;

  void _open(MedTask task, {required bool wide}) {
    if (wide) {
      setState(() => _selectedId = task.id);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => TaskDetailScreen(id: task.id)),
    );
  }

  void _add() => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => const TaskFormScreen()),
  );

  @override
  Widget build(BuildContext context) {
    final ward = context.select<SettingsModel, String>((m) => m.ward);
    return Scaffold(
      appBar: AppBar(
        title: Text('My round · $ward'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: context.read<RoundsModel>().load,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add a dose',
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 600;
            final list = RoundList(
              selectedId: wide ? _selectedId : null,
              onTap: (t) => _open(t, wide: wide),
              onAdd: _add,
            );
            if (!wide) return list;
            return Row(
              children: [
                Expanded(flex: 2, child: list),
                const VerticalDivider(width: 1),
                Expanded(flex: 3, child: _pane()),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _pane() => switch (_selectedId) {
    final id? => TaskDetailView(
      key: ValueKey(id),
      id: id,
      onDeleted: () => setState(() => _selectedId = null),
    ),
    null => const MessageView(
      icon: Icons.assignment_outlined,
      title: 'No dose selected',
      text: 'Pick one from the list.',
    ),
  };
}
