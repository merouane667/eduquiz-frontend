// lib/src/routes/app_router.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Pages
import '../features/landing/landing_page.dart';
import '../features/auth/login_page.dart';
import '../features/auth/register_page.dart';
import '../features/home/home_page.dart';
import '../features/profile/profile_page.dart';
import '../features/leaderboard/leaderboard_page.dart';
import '../features/quiz/quiz_page.dart';
import '../features/quiz/quizzes_page.dart';
import '../features/quiz/result_page.dart';
import '../features/stats/stats_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  print('appRouterProvider: building GoRouter with ShellRoute');

  return GoRouter(
    initialLocation: '/',

    routes: [
      // Public routes
      GoRoute(
        path: '/',
        name: 'landing',
        builder: (context, state) => const LandingPage(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),

      // ================================
      //          SHELL ROUTE
      // ================================
      ShellRoute(
        builder: (BuildContext context, GoRouterState state, Widget child) {
          // Convert location to selected tab
          int _locationToIndex(String location) {
            if (location.startsWith('/app/leaderboard')) return 1;
            if (location.startsWith('/app/stats')) return 2;
            if (location.startsWith('/app/profile')) return 3;
            return 0;
          }

          // NEW SYNTAX for go_router v14+
          final currentLocation = GoRouter.of(context)
              .routerDelegate
              .currentConfiguration
              .uri
              .toString();

          final currentIndex = _locationToIndex(currentLocation);

          return Scaffold(
            body: child,
            bottomNavigationBar: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: currentIndex,
              onTap: (index) {
                const tabs = [
                  '/app/home',
                  '/app/leaderboard',
                  '/app/stats',
                  '/app/profile',
                ];
                GoRouter.of(context).go(tabs[index]);
              },
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.leaderboard_outlined),
                  label: 'Leaderboard',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.bar_chart_outlined),
                  label: 'Stats',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  label: 'Profile',
                ),
              ],
            ),
          );
        },
        routes: [
          GoRoute(
            path: '/app/home',
            name: 'app_home',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/app/leaderboard',
            name: 'app_leaderboard',
            builder: (context, state) => const LeaderboardPage(),
          ),
          GoRoute(
            path: '/app/stats',
            name: 'app_stats',
            builder: (context, state) => const StatsPage(),
          ),
          GoRoute(
            path: '/app/profile',
            name: 'app_profile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),

      // ================================
      //     OTHER STANDALONE ROUTES
      // ================================

      GoRoute(
        path: '/quizzes/:categoryId',
        name: 'quizzes_by_category',
        builder: (context, state) {
          final catId = state.pathParameters['categoryId'] ?? '0';
          return QuizzesPage(categoryId: catId);
        },
      ),

      GoRoute(
        path: '/quiz/:quizId',
        name: 'quiz',
        builder: (context, state) {
          final quizId = state.pathParameters['quizId'] ?? '0';
          return QuizPage(quizId: quizId);
        },
      ),

      GoRoute(
        path: '/result',
        name: 'result',
        builder: (context, state) {
          return ResultPage(resultData: state.extra);
        },
      ),
    ],

    // Error / 404 page
    errorBuilder: (context, state) {
      return Scaffold(
        appBar: AppBar(title: const Text('Page Not Found')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Page Not Found', style: TextStyle(fontSize: 18)),
              const SizedBox(height: 8),
              Text(state.error.toString()),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => GoRouter.of(context).go('/'),
                child: const Text('Home'),
              ),
            ],
          ),
        ),
      );
    },
  );
});
