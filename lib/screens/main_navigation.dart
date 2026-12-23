import 'package:flutter/material.dart';
import '../constants.dart';
import 'locations_screen.dart';
import 'shoots_screen.dart';
import 'weather_scout_screen.dart';
import 'profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    LocationsScreen(),
    ShootsScreen(),
    WeatherScoutScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: kPrimaryColor,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.location_on), label: 'المواقع'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'الحجوزات'),
          BottomNavigationBarItem(icon: Icon(Icons.wb_sunny), label: 'الطقس'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'البروفايل'),
        ],
      ),
    );
  }
}