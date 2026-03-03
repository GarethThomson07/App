import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'config/app_config.dart';
import 'features/admin/admin_panel_screen.dart';
import 'features/announcements/home_screen.dart';
import 'features/auth/auth_screen.dart';
import 'features/auth/profile_setup_screen.dart';
import 'features/claims/submit_claim_screen.dart';
import 'features/leaderboards/leaderboards_screen.dart';
import 'features/profile/profile_screen.dart';

class AquariumClubApp extends StatelessWidget {
  const AquariumClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConfig.appName,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      routerConfig: _router,
    );
  }
}

final _router = GoRouter(
  refreshListenable: GoRouterRefreshStream(FirebaseAuth.instance.authStateChanges()),
  redirect: (context, state) {
    final user = FirebaseAuth.instance.currentUser;
    final isAuthRoute = state.matchedLocation == '/auth';
    final isSetupRoute = state.matchedLocation == '/profile-setup';
    if (user == null) return isAuthRoute ? null : '/auth';
    if (isAuthRoute) return '/';
    if (isSetupRoute) return null;
    return null;
  },
  routes: [
    GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
    GoRoute(path: '/profile-setup', builder: (context, state) => const ProfileSetupScreen()),
    ShellRoute(
      builder: (context, state, child) => AppScaffold(child: child),
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
        GoRoute(path: '/leaderboards', builder: (context, state) => const LeaderboardsScreen()),
        GoRoute(path: '/submit-claim', builder: (context, state) => const SubmitClaimScreen()),
        GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
        GoRoute(path: '/admin', builder: (context, state) => const AdminPanelScreen()),
      ],
    ),
  ],
);

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppScaffold extends StatelessWidget {
  const AppScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    int idx = 0;
    if (location == '/leaderboards') idx = 1;
    if (location == '/submit-claim') idx = 2;
    if (location == '/profile') idx = 3;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (value) {
          switch (value) {
            case 0:
              context.go('/');
            case 1:
              context.go('/leaderboards');
            case 2:
              context.go('/submit-claim');
            case 3:
              context.go('/profile');
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.emoji_events_outlined), label: 'Leaders'),
          NavigationDestination(icon: Icon(Icons.add_circle_outline), label: 'Claim'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
