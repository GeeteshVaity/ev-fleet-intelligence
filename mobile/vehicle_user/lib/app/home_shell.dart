import 'package:flutter/material.dart';

import '../features/bookings/presentation/screens/bookings_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/stations/presentation/screens/explore_screen.dart';
import '../features/vehicles/presentation/screens/vehicles_screen.dart';
import '../shared/widgets/vehicle_user_bottom_navigation.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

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
        children: const [
          ExploreScreen(),
          BookingsScreen(),
          VehiclesScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: VehicleUserBottomNavigation(
        currentIndex: _index,
        onDestinationSelected: (value) {
          setState(() {
            _index = value;
          });
        },
      ),
    );
  }
}
