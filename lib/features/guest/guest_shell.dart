import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'screens/guest_home_screen.dart';
import 'screens/courses_screen.dart';
import 'screens/events_screen.dart';
import 'screens/community_screen.dart';
import 'screens/my_journey_screen.dart';

class GuestShell extends StatefulWidget {
  const GuestShell({super.key});
  @override
  State<GuestShell> createState() => _GuestShellState();
}

class _GuestShellState extends State<GuestShell> {
  int selectedIndex = 0;
  final pages = const [
    GuestHomeScreen(), CoursesScreen(), EventsScreen(),
    CommunityScreen(), MyJourneyScreen(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: IndexedStack(index: selectedIndex, children: pages)),
    bottomNavigationBar: NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (value) => setState(() => selectedIndex = value),
      backgroundColor: AppColors.paper,
      indicatorColor: AppColors.gold.withValues(alpha: .18),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.music_note_outlined), selectedIcon: Icon(Icons.music_note), label: 'Courses'),
        NavigationDestination(icon: Icon(Icons.event_outlined), selectedIcon: Icon(Icons.event), label: 'Events'),
        NavigationDestination(icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups), label: 'Community'),
        NavigationDestination(icon: Icon(Icons.route_outlined), selectedIcon: Icon(Icons.route), label: 'My Journey'),
      ],
    ),
  );
}
