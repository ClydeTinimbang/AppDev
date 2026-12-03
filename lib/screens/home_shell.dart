import 'package:flutter/material.dart';

import 'device_dashboard_page.dart';
import 'directory_page.dart';
import 'placeholder_page.dart';
import 'smart_dashboard_page.dart';

/// Bottom navigation shell. Starts on the Smart Dashboard.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 5;

  static const _pages = <Widget>[
    PlaceholderPage(title: 'Home', icon: Icons.dashboard_outlined),
    PlaceholderPage(title: 'Study', icon: Icons.school_outlined),
    DirectoryPage(),
    PlaceholderPage(title: 'Settings', icon: Icons.settings_outlined),
    DeviceDashboardPage(),
    SmartDashboardPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.school_outlined), label: 'Study'),
          NavigationDestination(icon: Icon(Icons.public), label: 'Directory'),
          NavigationDestination(
              icon: Icon(Icons.settings_outlined), label: 'Settings'),
          NavigationDestination(icon: Icon(Icons.sensors), label: 'Device'),
          NavigationDestination(icon: Icon(Icons.hub), label: 'Smart'),
        ],
      ),
    );
  }
}
