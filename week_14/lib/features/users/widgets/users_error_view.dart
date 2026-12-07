import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import 'generic_error_view.dart';
import 'message_view.dart';
import 'offline_view.dart';
import 'server_error_view.dart';

/// Picks the right error screen for each ApiException.
class UsersErrorView extends StatelessWidget {
  const UsersErrorView(this.error, {super.key, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => switch (error) {
    NoConnectionException() => Offline(onRetry: onRetry),
    NotFoundException() || UnauthorizedException() => const MessageView(
      icon: Icons.block,
      title: 'Not available',
      message: 'The server refused this request.',
    ),
    ServerException(:final status) => ServerError(status, onRetry: onRetry),
    BadResponseException() => const GenericError(),
  };
}
