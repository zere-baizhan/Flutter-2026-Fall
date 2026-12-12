import 'package:flutter/material.dart';

import 'features/drugs/drug_search_screen.dart';
import 'features/rounds/my_round_screen.dart';
import 'features/settings/settings_screen.dart';

/// Three tabs. IndexedStack keeps each one as the nurse left it.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _tab,
      children: const [MyRoundScreen(), DrugSearchScreen(), SettingsScreen()],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (i) {
        FocusScope.of(context).unfocus();
        setState(() => _tab = i);
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.assignment_outlined),
          label: 'My round',
        ),
        NavigationDestination(
          icon: Icon(Icons.medication_outlined),
          label: 'Drugs',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          label: 'Settings',
        ),
      ],
    ),
  );
}
