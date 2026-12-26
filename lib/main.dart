import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/app_database.dart';
import 'data/user_repository.dart';
import 'providers/auth_provider.dart';
import 'router.dart';

void main() => runApp(
      CargoApp(userRepository: SqliteUserRepository(AppDatabase())),
    );

class CargoApp extends StatefulWidget {
  const CargoApp({super.key, required this.userRepository});

  final UserRepository userRepository;

  @override
  State<CargoApp> createState() => _CargoAppState();
}

class _CargoAppState extends State<CargoApp> {
  late final AuthProvider _auth = AuthProvider(widget.userRepository)..init();
  late final GoRouter _router = createRouter(_auth);

  @override
  void dispose() {
    _router.dispose();
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _auth,
      child: MaterialApp.router(
        title: 'Карго',
        theme: ThemeData(colorSchemeSeed: Colors.indigo),
        routerConfig: _router,
      ),
    );
  }
}
