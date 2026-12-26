import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/parcel_provider.dart';
import '../widgets/message_view.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    if (!mounted) return;
    final user = context.read<AuthProvider>().user;
    if (user != null) await context.read<ParcelProvider>().load(user.id);
  }

  @override
  Widget build(BuildContext context) {
    final parcels = context.watch<ParcelProvider>();
    final Widget body;
    if (parcels.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (parcels.error != null) {
      body = MessageView(parcels.error!, onRetry: _load);
    } else if (parcels.items.isEmpty) {
      body = const MessageView('Ачаа алга байна');
    } else {
      body = ListView(
        children: [
          for (final p in parcels.items)
            ListTile(
              title: Text(p.trackCode),
              subtitle: Text(p.status.label),
              trailing: Text(p.price == null ? '—' : '${p.price}₮'),
              onTap: () => context.go('/home/parcel/${p.id}'),
            ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Миний ачаа'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Гарах',
            onPressed: context.read<AuthProvider>().logout,
          ),
        ],
      ),
      body: body,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Нийт төлбөр: ${parcels.total}₮',
              style: Theme.of(context).textTheme.titleMedium),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/home/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
