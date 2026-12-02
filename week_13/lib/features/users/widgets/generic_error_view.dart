import 'package:flutter/material.dart';

import 'message_view.dart';

class GenericError extends StatelessWidget {
  const GenericError({super.key});

  @override
  Widget build(BuildContext context) => const MessageView(
    icon: Icons.bug_report,
    title: 'Something went wrong',
    message: 'We could not read the server\'s answer. This is a bug.',
  );
}
