import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../settings_model.dart';

/// Lets a tester point a debug build at another API host.
/// Only ever shown behind `kDebugMode`.
class DevHostTile extends StatelessWidget {
  const DevHostTile({super.key});

  Future<void> _edit(BuildContext context) async {
    final settings = context.read<SettingsModel>();
    final controller = TextEditingController(text: settings.devHost ?? '');
    final host = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('API host'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'empty = use the build default',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (host == null) return;
    await settings.setDevHost(host);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Restart the app to use the new host')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final devHost = context.watch<SettingsModel>().devHost;
    return ListTile(
      leading: const Icon(Icons.developer_mode),
      title: const Text('Developer: API host'),
      subtitle: Text(devHost ?? 'build default'),
      onTap: () => _edit(context),
    );
  }
}
