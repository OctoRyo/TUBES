import 'package:flutter/material.dart';

class AppNavigationShell extends StatefulWidget {
  final Widget tableMonitorScreen;
  final Widget customerMonitorScreen;

  const AppNavigationShell({
    super.key,
    required this.tableMonitorScreen,
    required this.customerMonitorScreen,
  });

  @override
  State<AppNavigationShell> createState() => _AppNavigationShellState();
}

class _AppNavigationShellState extends State<AppNavigationShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Deliberately switches the active widget instead of using IndexedStack
    // so phone camera detection and CCTV snapshot polling never run together.
    final activeScreen = _selectedIndex == 0
        ? widget.tableMonitorScreen
        : widget.customerMonitorScreen;

    return Scaffold(
      body: activeScreen,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          if (_selectedIndex == index) return;
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.table_restaurant_outlined),
            selectedIcon: Icon(Icons.table_restaurant),
            label: 'Pantau Meja',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Pelanggan',
          ),
        ],
      ),
    );
  }
}
