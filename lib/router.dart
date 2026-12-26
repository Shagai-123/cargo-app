import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'models/app_user.dart';
import 'providers/auth_provider.dart';
import 'providers/parcel_provider.dart';
import 'screens/admin_home_screen.dart';
import 'screens/admin_parcel_screen.dart';
import 'screens/customer_home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/parcel_detail_screen.dart';
import 'screens/parcel_form_screen.dart';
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

int _id(GoRouterState state) =>
    int.tryParse(state.pathParameters['id'] ?? '') ?? -1;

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
        GoRoute(
          path: '/home',
          builder: (_, _) => const CustomerHomeScreen(),
          routes: [
            GoRoute(path: 'add', builder: (_, _) => const ParcelFormScreen()),
            GoRoute(
              path: 'parcel/:id',
              builder: (_, state) =>
                  ParcelDetailScreen(parcelId: _id(state)),
              routes: [
                GoRoute(
                  path: 'edit',
                  redirect: (context, state) =>
                      context.read<ParcelProvider>().byId(_id(state)) == null
                          ? '/home'
                          : null,
                  builder: (context, state) => ParcelFormScreen(
                    parcel: context.read<ParcelProvider>().byId(_id(state)),
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/admin',
          builder: (_, _) => const AdminHomeScreen(),
          routes: [
            GoRoute(
              path: 'parcel/:id',
              builder: (_, state) => AdminParcelScreen(parcelId: _id(state)),
            ),
          ],
        ),
      ],
    );
