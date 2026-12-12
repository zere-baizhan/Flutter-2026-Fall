import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/message_view.dart';
import 'settings_model.dart';

/// First launch only.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: MessageView(
        icon: Icons.medical_services_outlined,
        title: 'Welcome to Ward Round',
        text:
            'See which doses are due on your shift, check the drug warnings, '
            'and mark each dose as given or skipped.\n\n'
            'All patients here are fictional.',
        actionLabel: 'Start',
        onAction: context.read<SettingsModel>().finishWelcome,
      ),
    ),
  );
}
