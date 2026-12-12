import 'package:flutter/material.dart';

import '../drug.dart';

/// Warnings, purpose and dosage. Used by the drug page and by a task.
class DrugFacts extends StatelessWidget {
  const DrugFacts({super.key, required this.drug});

  final Drug drug;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: colors.errorContainer,
          child: _Fact(
            title: 'Warnings',
            text: drug.warnings,
            color: colors.onErrorContainer,
          ),
        ),
        Card(
          child: _Fact(title: 'Purpose', text: drug.purpose),
        ),
        Card(
          child: _Fact(title: 'Dosage', text: drug.dosage),
        ),
      ],
    );
  }
}

/// openFDA texts can be pages long: short first, the rest on demand.
class _Fact extends StatefulWidget {
  const _Fact({required this.title, required this.text, this.color});

  final String title;
  final String? text;
  final Color? color;

  @override
  State<_Fact> createState() => _FactState();
}

class _FactState extends State<_Fact> {
  static const _shortLength = 300;
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final full = widget.text ?? 'Not stated on the label.';
    final long = full.length > _shortLength;
    final shown = long && !_open ? '${full.substring(0, _shortLength)}…' : full;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: widget.color),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(shown),
            if (long)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: widget.color),
                onPressed: () => setState(() => _open = !_open),
                child: Text(_open ? 'Show less' : 'Show full text'),
              ),
          ],
        ),
      ),
    );
  }
}
