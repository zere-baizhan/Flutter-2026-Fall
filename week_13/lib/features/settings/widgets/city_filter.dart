import 'package:flutter/material.dart';

/// Dropdown that picks one city, or null for "All cities".
class CityFilter extends StatelessWidget {
  const CityFilter({
    super.key,
    required this.cities,
    required this.selected,
    required this.onChanged,
  });

  final List<String> cities;
  final String? selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: DropdownButtonFormField<String?>(
        initialValue: selected,
        decoration: const InputDecoration(
          labelText: 'Show users from',
          prefixIcon: Icon(Icons.location_city),
          border: OutlineInputBorder(),
        ),
        items: [
          const DropdownMenuItem<String?>(
            value: null,
            child: Text('All cities'),
          ),
          for (final c in cities)
            DropdownMenuItem<String?>(value: c, child: Text(c)),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
