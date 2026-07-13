import 'package:flutter/material.dart';
import '../widgets/shared_widgets.dart';
import 'overview_screen.dart';
import 'incident_log_screen.dart';
import 'map_screen.dart';
import 'reminders_screen.dart';
import 'settings_screen.dart';

class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key, this.initialIndex = 0});
  final int initialIndex;

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  late int _selectedIndex = widget.initialIndex;

  final List<Widget> _screens = const [
    OverviewScreen(),
    MapScreen(),
    RemindersScreen(),
    IncidentLogScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: CareBottomNav(
        currentIndex: _selectedIndex,
        onChanged: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
