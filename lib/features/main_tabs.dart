import 'package:flutter/material.dart';
import 'home.dart';
import 'explore.dart';
import 'trip_summary.dart';

import '../widgets/tab_bar.dart';

class MainTabs extends StatefulWidget {
  const MainTabs({super.key});

  @override
  State<MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<MainTabs> {
  int _selectedIndex = 0;

  // ✅ All tab pages
  final List<Widget> _pages = const [
    HomePage(),        // index 0
    ExplorePage(),     // index 1 (your screenshot Explore)
    TripSummary(),     // index 2 (floating + button)
    Placeholder(),     // index 3 Wallet
    //ProfilePage(),     // index 4 Me
  ];

  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,

      // ✅ Switch pages here
      body: _pages[_selectedIndex],

      // ✅ Bottom nav stays fixed
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemSelected: _onTabSelected,
      ),
    );
  }
}
