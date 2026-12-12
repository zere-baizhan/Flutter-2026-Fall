import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/ui/error_view.dart';
import 'auth_model.dart';
import 'fake_auth_repository.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState?.validate() ?? false) {
      context.read<AuthModel>().login(_username.text, _password.text);
    }
  }

  void _fillDemo() {
    _username.text = FakeAuthRepository.username;
    _password.text = FakeAuthRepository.password;
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<AuthModel, bool>((m) => m.submitting);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Ward Round',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 16),
                    const _LoginMessage(),
                    ..._fields(busy),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: busy ? null : _submit,
                      child: Text(busy ? 'Signing in…' : 'Sign in'),
                    ),
                    TextButton(
                      onPressed: busy ? null : _fillDemo,
                      child: const Text('Use the demo account'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _fields(bool busy) => [
    TextFormField(
      controller: _username,
      enabled: !busy,
      autocorrect: false,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Username'),
      validator: (v) => (v ?? '').trim().isEmpty ? 'Enter your username' : null,
    ),
    const SizedBox(height: 8),
    TextFormField(
      controller: _password,
      enabled: !busy,
      obscureText: true,
      decoration: const InputDecoration(labelText: 'Password'),
      validator: (v) => (v ?? '').isEmpty ? 'Enter your password' : null,
      onFieldSubmitted: (_) => _submit(),
    ),
  ];
}

/// Why login failed, or why the nurse is here again.
class _LoginMessage extends StatelessWidget {
  const _LoginMessage();

  @override
  Widget build(BuildContext context) {
    final model = context.watch<AuthModel>();
    final text = switch (model.error) {
      BadRequestException() => 'Wrong username or password.',
      final e? => '${describeError(e).title}. ${describeError(e).text}',
      null when model.expired => 'Your session expired. Please sign in again.',
      null => null,
    };
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }
}
