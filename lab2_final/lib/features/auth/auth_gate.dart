import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/loading_view.dart';
import '../settings/settings_model.dart';
import '../settings/welcome_screen.dart';
import 'auth_model.dart';
import 'login_screen.dart';

/// what to show
class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthModel, AuthStatus>((m) => m.status);
    final welcomed = context.select<SettingsModel, bool>((m) => m.welcomed);
    return switch (status) {
      AuthStatus.checking => const Scaffold(body: LoadingView()),
      AuthStatus.signedIn => home,
      AuthStatus.signedOut when !welcomed => const WelcomeScreen(),
      AuthStatus.signedOut => const LoginScreen(),
    };
  }
}
