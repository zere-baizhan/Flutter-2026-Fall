import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/confirm_dialog.dart';
import '../auth/auth_model.dart';
import 'about_screen.dart';
import 'app_settings.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthModel>();
    final yes = await confirm(
      context,
      title: 'Sign out?',
      text: 'You will need your username and password to come back.',
      action: 'Sign out',
    );
    if (yes) await auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final nurse = context.select<AuthModel, String?>((m) => m.nurse?.fullName);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          children: [
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(nurse ?? 'Signed in'),
              subtitle: nurse == null ? const Text('Name not loaded') : null,
            ),
            const Divider(),
            _ThemePicker(settings: settings),
            _WardPicker(settings: settings),
            SwitchListTile(
              title: const Text('Open My round with planned only'),
              value: settings.plannedOnly,
              onChanged: settings.setPlannedOnly,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sign out'),
              onTap: () => _signOut(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemePicker extends StatelessWidget {
  const _ThemePicker({required this.settings});

  final SettingsModel settings;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: DropdownButtonFormField<AppTheme>(
      initialValue: settings.theme,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Theme'),
      items: const [
        DropdownMenuItem(value: AppTheme.system, child: Text('Like the phone')),
        DropdownMenuItem(value: AppTheme.light, child: Text('Light')),
        DropdownMenuItem(value: AppTheme.dark, child: Text('Dark')),
      ],
      onChanged: (t) => settings.setTheme(t ?? AppTheme.system),
    ),
  );
}

class _WardPicker extends StatelessWidget {
  const _WardPicker({required this.settings});

  final SettingsModel settings;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: DropdownButtonFormField<String>(
      initialValue: settings.ward,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Ward'),
      items: [
        for (final w in wards) DropdownMenuItem(value: w, child: Text(w)),
      ],
      onChanged: (w) => settings.setWard(w ?? wards.first),
    ),
  );
}
