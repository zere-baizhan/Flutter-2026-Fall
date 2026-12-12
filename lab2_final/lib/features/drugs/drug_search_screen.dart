import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/message_view.dart';
import '../auth/auth_model.dart';
import 'drug.dart';
import 'drug_detail_screen.dart';
import 'drug_repository.dart';
import 'drugs_model.dart';
import 'widgets/drug_results.dart';

/// The catalogue tab: from 600 px the list and the drug sit side by side.
class DrugSearchScreen extends StatefulWidget {
  const DrugSearchScreen({super.key});

  @override
  State<DrugSearchScreen> createState() => _DrugSearchScreenState();
}

class _DrugSearchScreenState extends State<DrugSearchScreen> {
  String? _selectedId;

  void _open(Drug drug, {required bool wide}) {
    if (wide) {
      setState(() => _selectedId = drug.id);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => DrugDetailScreen(id: drug.id)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Drugs')),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 600;
          final list = DrugSearchPane(
            selectedId: wide ? _selectedId : null,
            onTap: (d) => _open(d, wide: wide),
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

  Widget _pane() => switch (_selectedId) {
    final id? => DrugDetailView(key: ValueKey(id), id: id),
    null => const MessageView(
      icon: Icons.medication_outlined,
      title: 'No drug selected',
      text: 'Pick one from the list.',
    ),
  };
}

/// The task form opens this one: a tap returns the drug.
class DrugPickerScreen extends StatelessWidget {
  const DrugPickerScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => DrugsModel(
      context.read<DrugRepository>(),
      onUnauthorized: context.read<AuthModel>().expire,
    ),
    child: Scaffold(
      appBar: AppBar(title: const Text('Choose a drug')),
      body: SafeArea(
        child: DrugSearchPane(onTap: (drug) => Navigator.pop(context, drug)),
      ),
    ),
  );
}

class DrugSearchPane extends StatefulWidget {
  const DrugSearchPane({super.key, required this.onTap, this.selectedId});

  final ValueChanged<Drug> onTap;
  final String? selectedId;

  @override
  State<DrugSearchPane> createState() => _DrugSearchPaneState();
}

class _DrugSearchPaneState extends State<DrugSearchPane> {
  late final _controller = TextEditingController(
    text: context.read<DrugsModel>().query,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    context.read<DrugsModel>().search('');
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          controller: _controller,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            labelText: 'Drug name',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              tooltip: 'Clear',
              icon: const Icon(Icons.clear),
              onPressed: _clear,
            ),
            border: const OutlineInputBorder(),
          ),
          onChanged: context.read<DrugsModel>().onQueryChanged, //query changed
          onSubmitted: context.read<DrugsModel>().search,
        ),
      ),
      Expanded(
        child: DrugResults(onTap: widget.onTap, selectedId: widget.selectedId),
      ),
    ],
  );
}
