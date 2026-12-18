import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import 'applications/applications_screen.dart';
import 'favorites/favorites_screen.dart';
import 'jobs/jobs_screen.dart';
import 'settings/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  static const _titles = ['Заказы', 'Избранное', 'Мои отклики', 'Настройки'];
  static const _screens = [
    JobsScreen(),
    FavoritesScreen(),
    ApplicationsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final favoriteCount = context.watch<AppState>().favorites.length;
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_selectedIndex])),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: _screens[_selectedIndex],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.work_outline),
            selectedIcon: Icon(Icons.work),
            label: 'Заказы',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text(favoriteCount.toString()),
              isLabelVisible: favoriteCount > 0,
              child: const Icon(Icons.bookmark_border),
            ),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Избранное',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_note),
            selectedIcon: Icon(Icons.assignment),
            label: 'Отклики',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Настройки',
          ),
        ],
      ),
    );
  }
}
