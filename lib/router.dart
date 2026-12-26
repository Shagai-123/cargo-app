import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'models/app_user.dart';
import 'providers/auth_provider.dart';
import 'screens/home_screens.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';

/// Ролийн хамгаалалт. null бол тухайн зам руу оруулна.
String? redirectFor({
  required bool ready,
  required AppUser? user,
  required String location,
}) {
  String? goTo(String path) => location == path ? null : path;

  if (!ready) return goTo('/splash');
  if (user == null) {
    return location == '/register' ? null : goTo('/login');
  }
  final home = user.isAdmin ? '/admin' : '/home';
  final allowed = location == home || location.startsWith('$home/');
  return allowed ? null : home;
}

GoRouter createRouter(AuthProvider auth) => GoRouter(
      initialLocation: '/splash',
      refreshListenable: auth,
      redirect: (context, state) => redirectFor(
        ready: auth.ready,
        user: auth.user,
        location: state.matchedLocation,
      ),
      routes: [
        GoRoute(
          path: '/splash',
          builder: (_, _) => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
        ),
        GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
        GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
        GoRoute(path: '/home', builder: (_, _) => const CustomerHomeScreen()),
        GoRoute(path: '/admin', builder: (_, _) => const AdminHomeScreen()),
      ],
    );
