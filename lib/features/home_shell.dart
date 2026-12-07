import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'appointments_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'today_screen.dart';
import 'treatments_screen.dart';

/// Navegación principal: menú deslizante arriba (pastillas que se desplazan
/// en horizontal) y secciones que también se cambian deslizando el dedo.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.lockAvailable, required this.onWipeAll});

  final bool lockAvailable;
  final Future<void> Function() onWipeAll;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _Section {
  const _Section(this.label, this.icon);
  final String label;
  final IconData icon;
}

const _sections = [
  _Section('Hoy', Icons.today_outlined),
  _Section('Tratamientos', Icons.medication_outlined),
  _Section('Citas', Icons.event_outlined),
  _Section('Historial', Icons.folder_outlined),
  _Section('Ajustes', Icons.settings_outlined),
];

class _HomeShellState extends State<HomeShell> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: _sections.length, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Image.asset(brandMarkAsset, height: 26, excludeFromSemantics: true),
            const SizedBox(width: 10),
            const Text(appName, style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TabBar(
              controller: _tabs,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              labelPadding: const EdgeInsets.symmetric(horizontal: 4),
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(24),
              ),
              labelColor: scheme.onPrimary,
              unselectedLabelColor: scheme.onSurfaceVariant,
              labelStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              unselectedLabelStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              splashBorderRadius: BorderRadius.circular(24),
              tabs: [
                for (final s in _sections)
                  Tab(
                    height: 44,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(s.icon, size: 20),
                          const SizedBox(width: 8),
                          Text(s.label),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabs,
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
    );
  }
}
