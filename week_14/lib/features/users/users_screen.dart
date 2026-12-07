import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'users_model.dart';
import 'widgets/empty_view.dart';
import 'widgets/loading_view.dart';
import 'widgets/stale_banner.dart';
import 'widgets/user_list.dart';
import 'widgets/users_error_view.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: const _UsersBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const NewUserScreen())),
        icon: const Icon(Icons.person_add),
        label: const Text('New user'),
      ),
    );
  }
}

class _UsersBody extends StatelessWidget {
  const _UsersBody();

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    final city = context.watch<SettingsModel>().city;

    if (m.loading && m.items.isEmpty) return const LoadingView();

    final shown = city == null
        ? m.items
        : m.items.where((u) => u.address.city == city).toList();

    final error = m.error;
    if (error != null) return UsersErrorView(error, onRetry: m.load);
    if (shown.isEmpty) return EmptyView(city: city);

    return Column(
      children: [
        if (m.fromCache) StaleBanner(loading: m.loading, onRetry: m.load),
        Expanded(
          child: RefreshIndicator(onRefresh: m.load, child: UserList(shown)),
        ),
      ],
    );
  }
}
