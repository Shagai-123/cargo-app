import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/parcel.dart';
import '../models/rules.dart';
import '../providers/auth_provider.dart';
import '../providers/parcel_provider.dart';
import '../widgets/message_view.dart';

String _date(DateTime d) => d.toString().substring(0, 16);

class ParcelDetailScreen extends StatefulWidget {
  const ParcelDetailScreen({super.key, required this.parcelId});

  final int parcelId;

  @override
  State<ParcelDetailScreen> createState() => _ParcelDetailScreenState();
}

class _ParcelDetailScreenState extends State<ParcelDetailScreen> {
  late final Future<List<StatusEntry>> _history =
      context.read<ParcelProvider>().repository.history(widget.parcelId);

  Future<void> _delete(Parcel parcel) async {
    final parcels = context.read<ParcelProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Ачааг устгах уу?'),
        content: Text(parcel.trackCode),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Болих'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Устгах'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final error = await parcels.delete(parcel);
    if (error == null) {
      router.go('/home');
    } else {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final parcel = context.watch<ParcelProvider>().byId(widget.parcelId);
    if (user == null || parcel == null) {
      return Scaffold(
          appBar: AppBar(), body: const MessageView('Ачаа олдсонгүй'));
    }
    final editable = canEditParcel(user, parcel);
    return Scaffold(
      appBar: AppBar(
        title: Text(parcel.trackCode),
        actions: [
          if (editable) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Засах',
              onPressed: () => context.go('/home/parcel/${parcel.id}/edit'),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: 'Устгах',
              onPressed: () => _delete(parcel),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(parcel.description),
          Text('Төлөв: ${parcel.status.label}'),
          Text('Жин: ${parcel.weight == null ? '—' : '${parcel.weight} кг'}'),
          Text('Үнэ: ${parcel.price == null ? '—' : '${parcel.price}₮'}'),
          const Divider(height: 32),
          FutureBuilder<List<StatusEntry>>(
            future: _history,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const MessageView('Түүх ачаалж чадсангүй');
              }
              final entries = snapshot.data;
              if (entries == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (entries.isEmpty) return const MessageView('Түүх алга');
              return Column(
                children: [
                  for (final e in entries)
                    ListTile(
                      title: Text(e.status.label),
                      subtitle: Text(_date(e.changedAt)),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
