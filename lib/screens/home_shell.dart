import 'package:flutter/material.dart';
import '../app_theme.dart';

/// App frame: branded app bar plus bottom navigation between the 3 tabs.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  // Pages are rebuilt on every tab switch so each one reloads fresh DB data.
  Widget _page() {
    switch (_index) {
      case 0:
        return const Center(child: Text('Planner coming soon'));
      case 1:
        return const Center(child: Text('Plans coming soon'));
      default:
        return const Center(child: Text('Menu coming soon'));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Row(children: [
        Icon(Icons.local_pizza, color: kAccent),
        SizedBox(width: 8),
        Text(kRestaurantName),
      ]),
    ),
    body: _page(),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (i) => setState(() => _index = i),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.edit_calendar), label: 'Planner'),
        NavigationDestination(icon: Icon(Icons.list_alt), label: 'Plans'),
        NavigationDestination(icon: Icon(Icons.restaurant_menu), label: 'Menu'),
      ],
    ),
  );
}