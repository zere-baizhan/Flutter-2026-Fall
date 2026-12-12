import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  /// A field, so a rebuild does not ask the platform again.
  final _info = PackageInfo.fromPlatform();

  static const _mode = kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About')),
    body: SafeArea(
      child: ListView(
        children: [
          FutureBuilder(
            future: _info,
            builder: (context, snapshot) => ListTile(
              title: const Text('Version'),
              subtitle: Text(switch (snapshot.data) {
                final i? => '${i.version} (${i.buildNumber})',
                null => snapshot.hasError ? 'unknown' : '…',
              }),
            ),
          ),
          const ListTile(title: Text('Mode'), subtitle: Text(_mode)),
          const ListTile(
            title: Text('Environment'),
            subtitle: Text(Env.useFakes ? '${Env.name} (fakes)' : Env.name),
          ),
          const ListTile(
            title: Text('Hosts'),
            subtitle: Text(
              'Drugs: ${Env.drugsHost}\n'
              'Tasks: ${Env.tasksHost}\n'
              'Login: ${Env.authHost}',
            ),
          ),
          const ListTile(
            title: Text('Please note'),
            subtitle: Text(
              'A student project. All patients are fictional. Drug labels come '
              'from openFDA and must not be used for medical decisions.',
            ),
          ),
          ListTile(
            title: const Text('Licences'),
            onTap: () => showLicensePage(context: context),
          ),
        ],
      ),
    ),
  );
}
