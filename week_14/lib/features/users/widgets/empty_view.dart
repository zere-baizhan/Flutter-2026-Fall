import 'package:flutter/material.dart';

import 'message_view.dart';

/// Shown when the list (after the city filter) has no users.
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, this.city});

  final String? city;

  @override
  Widget build(BuildContext context) => MessageView(
    icon: Icons.person_search,
    title: 'No users',
    message: city == null ? 'The list is empty.' : 'Nobody lives in $city.',
  );
}
