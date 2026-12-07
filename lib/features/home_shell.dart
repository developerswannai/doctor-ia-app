import 'package:flutter/material.dart';

import 'appointments_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'today_screen.dart';
import 'treatments_screen.dart';

/// Navegación principal con 5 pestañas.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.lockAvailable, required this.onWipeAll});

  final bool lockAvailable;
  final Future<void> Function() onWipeAll;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const TodayScreen(),
          const TreatmentsScreen(),
          const AppointmentsScreen(),
          const HistoryScreen(),
          SettingsScreen(
            lockAvailable: widget.lockAvailable,
            onWipeAll: widget.onWipeAll,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today_outlined), selectedIcon: Icon(Icons.today), label: 'Hoy'),
          NavigationDestination(icon: Icon(Icons.medication_outlined), selectedIcon: Icon(Icons.medication), label: 'Tratamientos'),
          NavigationDestination(icon: Icon(Icons.event_outlined), selectedIcon: Icon(Icons.event), label: 'Citas'),
          NavigationDestination(icon: Icon(Icons.folder_outlined), selectedIcon: Icon(Icons.folder), label: 'Historial'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Ajustes'),
        ],
      ),
    );
  }
}
