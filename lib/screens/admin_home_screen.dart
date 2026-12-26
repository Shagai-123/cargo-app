import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/parcel_status.dart';
import '../providers/admin_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/message_view.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  late final _search =
      TextEditingController(text: context.read<AdminProvider>().query);

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (mounted) await context.read<AdminProvider>().load();
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final visible = admin.visible;
    final Widget body;
    if (admin.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (admin.error != null) {
      body = MessageView(admin.error!, onRetry: _load);
    } else if (visible.isEmpty) {
      body = const MessageView('Ачаа алга байна');
    } else {
      body = ListView(
        children: [
          for (final a in visible)
            ListTile(
              title: Text(a.parcel.trackCode),
              subtitle: Text('${a.ownerName} · ${a.ownerPhone}'),
              trailing: Text(a.parcel.status.label),
              onTap: () => context.go('/admin/parcel/${a.parcel.id}'),
            ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Бүх ачаа'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Гарах',
            onPressed: context.read<AuthProvider>().logout,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _search,
              onChanged: admin.search,
              decoration: const InputDecoration(
                labelText: 'Трак код эсвэл утас',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final s in ParcelStatus.values)
                FilterChip(
                  label: Text('${s.label} (${admin.count(s)})'),
                  selected: admin.filter == s,
                  onSelected: (_) => admin.toggleFilter(s),
                ),
            ],
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
