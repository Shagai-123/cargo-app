import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

// Түр дэлгэцүүд. Дараагийн алхмуудад жагсаалтаар солино.

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const _Home(title: 'Миний ачаа');
}

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const _Home(title: 'Админ');
}

class _Home extends StatelessWidget {
  const _Home({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Гарах',
            onPressed: auth.logout,
          ),
        ],
      ),
      body: Center(child: Text(auth.user?.name ?? '')),
    );
  }
}
