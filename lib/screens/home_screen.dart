import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/workout_provider.dart';
import 'new_session_screen.dart';
import 'progress_screen.dart';
import 'sessions_screen.dart';
import 'settings_screen.dart';

/// The bottom navigation bar and its three tabs.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final status = context.select((WorkoutProvider p) => p.status);

    return Scaffold(
      body: switch (_tab) {
        0 => const SessionsScreen(),
        1 => const ProgressScreen(),
        _ => const SettingsScreen(),
      },
      floatingActionButton: _tab == 0 && status == LoadStatus.ready
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NewSessionScreen()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('New session'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: 'Sessions',
          ),
          NavigationDestination(
            icon: Icon(Icons.trending_up),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
