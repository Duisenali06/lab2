import 'package:flutter/material.dart';

import 'features/account/settings_screen.dart';
import 'features/bookings/bookings_list_screen.dart';
import 'features/movies/movies_list_screen.dart';

/// The app shell: bottom navigation between the features. It sits next to
/// app.dart because it knows every feature, and core/ must know none.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  void _select(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps each tab's scroll position and search text.
      body: IndexedStack(
        index: _tab,
        children: [
          const MoviesListScreen(),
          BookingsListScreen(onFindMovie: () => _select(0)),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _select,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.movie), label: 'Афиша'),
          NavigationDestination(
            icon: Icon(Icons.event_seat),
            label: 'Мои брони',
          ),
          NavigationDestination(icon: Icon(Icons.person), label: 'Профиль'),
        ],
      ),
    );
  }
}
