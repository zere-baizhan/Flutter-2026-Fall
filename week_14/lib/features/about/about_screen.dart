import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../settings/settings_model.dart';

/// Tells you exactly which build you are holding.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static String get buildMode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    final devHost = context.watch<SettingsModel>().devHost;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final info = snapshot.data;
          return ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(
                  info == null
                      ? 'Version …'
                      : 'Version ${info.version} (${info.buildNumber})',
                ),
                subtitle: Text(info?.packageName ?? ''),
              ),
              ListTile(
                leading: const Icon(Icons.build),
                title: const Text('Build mode'),
                trailing: Text(buildMode),
              ),
              ListTile(
                leading: const Icon(Icons.layers),
                title: const Text('Environment'),
                trailing: Text(Env.name),
              ),
              ListTile(
                leading: const Icon(Icons.dns),
                title: const Text('API host'),
                subtitle: Text(
                  Env.useFakes ? '${Env.host} (fakes: no network)' : Env.host,
                ),
              ),
              if (kDebugMode && devHost != null)
                ListTile(
                  leading: const Icon(Icons.developer_mode),
                  title: const Text('Developer host override'),
                  subtitle: Text(devHost),
                ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.description),
                title: const Text('Open-source licences'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Users',
                  applicationVersion: info == null
                      ? null
                      : '${info.version} (${info.buildNumber})',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
