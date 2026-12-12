import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/error_view.dart';
import '../../core/ui/format.dart';
import '../drugs/drug.dart';
import '../drugs/drug_search_screen.dart';
import 'med_task.dart';
import 'rounds_model.dart';
import 'task_validators.dart';

/// [task] is null → a new dose.
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.task});

  final MedTask? task;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _form = GlobalKey<FormState>();
  late final MedTask? _old = widget.task;
  late final _patient = TextEditingController(text: _old?.patientName);
  late final _room = TextEditingController(text: _old?.room);
  late final _dose = TextEditingController(text: _old?.dose);
  late final _note = TextEditingController(text: _old?.note);

  late ({String id, String name})? _drug = switch (_old) {
    final t? => (id: t.drugId, name: t.drugName),
    null => null,
  };
  late DateTime _dueAt =
      _old?.dueAt ?? DateTime.now().add(const Duration(hours: 1));
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_patient, _room, _dose, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDrug(FormFieldState<Object> field) async {
    final drug = await Navigator.push(
      context,
      MaterialPageRoute<Drug>(builder: (_) => const DrugPickerScreen()),
    );
    if (drug == null || !mounted) return;
    setState(() => _drug = (id: drug.id, name: drug.brandName));
    field.didChange(drug);
  }

  Future<void> _pickTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueAt,
      firstDate: _dueAt.subtract(const Duration(days: 7)),
      lastDate: _dueAt.add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueAt),
    );
    if (time == null || !mounted) return;
    setState(() {
      _dueAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    final drug = _drug;
    if (!(_form.currentState?.validate() ?? false) || drug == null) return;
    setState(() => _saving = true);
    final rounds = context.read<RoundsModel>();
    final note = _note.text.trim();
    final task = MedTask(
      id: _old?.id ?? '',
      patientName: _patient.text.trim(),
      room: _room.text.trim(),
      drugId: drug.id,
      drugName: drug.name,
      dose: _dose.text.trim(),
      dueAt: _dueAt,
      status: _old?.status ?? TaskStatus.planned,
      givenAt: _old?.givenAt,
      note: note.isEmpty ? null : note,
      photoPath: _old?.photoPath,
    );
    final error = _old == null
        ? await rounds.create(task)
        : await rounds.save(task);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context);
      return;
    }
    setState(() => _saving = false);
    showError(context, error);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_old == null ? 'New dose' : 'Edit dose')),
    body: SafeArea(
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              _text(_patient, 'Patient', required: 'Enter the patient'),
              _text(_room, 'Room', required: 'Enter the room'),
              _drugField(),
              TextFormField(
                controller: _dose,
                enabled: !_saving,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Dose',
                  hintText: '500 mg',
                ),
                validator: validateDose,
              ),
              OutlinedButton.icon(
                onPressed: _saving ? null : _pickTime,
                icon: const Icon(Icons.schedule),
                label: Text('Due ${formatDateTime(_dueAt)}'),
              ),
              _text(_note, 'Note (optional)'),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Saving…' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _text(
    TextEditingController controller,
    String label, {
    String? required,
  }) => TextFormField(
    controller: controller,
    enabled: !_saving,
    textCapitalization: TextCapitalization.sentences,
    textInputAction: TextInputAction.next,
    decoration: InputDecoration(labelText: label),
    validator: required == null ? null : (v) => validateRequired(v, required),
  );

  Widget _drugField() => FormField<Object>(
    validator: (_) => _drug == null ? 'Choose a drug' : null,
    builder: (field) => InputDecorator(
      decoration: InputDecoration(
        labelText: 'Drug',
        errorText: field.errorText,
      ),
      isEmpty: _drug == null,
      child: Row(
        children: [
          Expanded(child: Text(_drug?.name ?? '')),
          TextButton(
            onPressed: _saving ? null : () => _pickDrug(field),
            child: const Text('Choose'),
          ),
        ],
      ),
    ),
  );
}
