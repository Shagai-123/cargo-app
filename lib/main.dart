import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/app_database.dart';
import 'data/parcel_repository.dart';
import 'data/user_repository.dart';
import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/parcel_provider.dart';
import 'router.dart';

void main() {
  final database = AppDatabase();
  runApp(CargoApp(
    userRepository: SqliteUserRepository(database),
    parcelRepository: SqliteParcelRepository(database),
  ));
}

class CargoApp extends StatefulWidget {
  const CargoApp({
    super.key,
    required this.userRepository,
    required this.parcelRepository,
  });

  final UserRepository userRepository;
  final ParcelRepository parcelRepository;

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
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _auth),
        ChangeNotifierProvider(
          create: (_) => ParcelProvider(widget.parcelRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => AdminProvider(widget.parcelRepository),
        ),
      ],
      child: MaterialApp.router(
        title: 'Карго',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo),
        routerConfig: _router,
      ),
    );
  }
}
