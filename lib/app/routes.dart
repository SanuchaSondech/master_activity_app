import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Temporary placeholder screen until feature views are implemented in future Sprints
class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          'Screen: $title',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const PlaceholderScreen(title: 'Home View'),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const PlaceholderScreen(title: 'Login View'),
      ),
      GoRoute(
        path: '/calendar',
        name: 'calendar',
        builder: (context, state) => const PlaceholderScreen(title: 'Calendar View'),
      ),
      GoRoute(
        path: '/calendar/share/:shareToken',
        name: 'shared_calendar',
        builder: (context, state) {
          final shareToken = state.pathParameters['shareToken'] ?? '';
          return PlaceholderScreen(title: 'Shared Calendar View ($shareToken)');
        },
      ),
      GoRoute(
        path: '/diary',
        name: 'diary',
        builder: (context, state) => const PlaceholderScreen(title: 'Diary View'),
      ),
      GoRoute(
        path: '/voting/:roomId',
        name: 'voting',
        builder: (context, state) {
          final roomId = state.pathParameters['roomId'] ?? '';
          return PlaceholderScreen(title: 'Voting Space ($roomId)');
        },
      ),
      GoRoute(
        path: '/expense',
        name: 'expense',
        builder: (context, state) => const PlaceholderScreen(title: 'Expense Splitter'),
      ),
      GoRoute(
        path: '/subscription',
        name: 'subscription',
        builder: (context, state) => const PlaceholderScreen(title: 'Subscription View'),
      ),
    ],
  );
});
