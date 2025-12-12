// lib/src/shared/widgets/custom_bottom_nav.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  final Widget child;
  final String location;
  const AppShell({required this.child, required this.location, super.key});

  int _indexFromLocation(String loc) {
    if (loc.startsWith('/app/leaderboard')) return 1;
    if (loc.startsWith('/app/profile')) return 2;
    return 0; // home default
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _indexFromLocation(location);
    return Scaffold(
      body: SafeArea(child: child),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (i) {
          switch (i) {
            case 0:
              GoRouter.of(context).go('/app/home');
              break;
            case 1:
              GoRouter.of(context).go('/app/leaderboard');
              break;
            case 2:
              GoRouter.of(context).go('/app/profile');
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.emoji_events_outlined), label: 'Leaderboard'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}