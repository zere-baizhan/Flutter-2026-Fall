import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import 'message_view.dart';

/// What the nurse reads for each kind of failure. The class is sealed, so a
/// new ApiException does not compile until it gets a line here.
({IconData icon, String title, String text}) describeError(ApiException e) =>
    switch (e) {
      NoConnectionException() => (
        icon: Icons.wifi_off,
        title: 'You are offline',
        text: 'Check the connection and try again.',
      ),
      ServerException(:final status) => (
        icon: Icons.cloud_off,
        title: 'Server problem ($status)',
        text: 'It is not your fault. Try again in a minute.',
      ),
      NotFoundException() => (
        icon: Icons.search_off,
        title: 'This is gone',
        text: 'Someone may have deleted it. Go back to the list.',
      ),
      UnauthorizedException() => (
        icon: Icons.lock_outline,
        title: 'Session expired',
        text: 'Please sign in again.',
      ),
      BadRequestException() => (
        icon: Icons.block,
        title: 'Request refused',
        text: 'The server did not accept this data. Check it and try again.',
      ),
      BadResponseException() => (
        icon: Icons.error_outline,
        title: 'Something went wrong',
        text: 'The server sent an answer we could not read.',
      ),
    };

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final m = describeError(error);
    final gone = error is NotFoundException && Navigator.canPop(context);
    return MessageView(
      icon: m.icon,
      title: m.title,
      text: m.text,
      actionLabel: gone ? 'Go back' : 'Retry',
      onAction: gone ? () => Navigator.pop(context) : onRetry,
    );
  }
}

/// For actions: one line at the bottom, the screen stays.
void showError(BuildContext context, ApiException e) {
  final m = describeError(e);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('${m.title}. ${m.text}')));
}
