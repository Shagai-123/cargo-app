import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/parcel.dart';
import '../models/rules.dart';
import '../providers/admin_provider.dart';
import '../widgets/history_list.dart';
import '../widgets/message_view.dart';

class AdminParcelScreen extends StatefulWidget {
  const AdminParcelScreen({super.key, required this.parcelId});

  final int parcelId;

  @override
  State<AdminParcelScreen> createState() => _AdminParcelScreenState();
}

class _AdminParcelScreenState extends State<AdminParcelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weight = TextEditingController();
  late Future<List<StatusEntry>> _history = _loadHistory();
  bool _saving = false;

  Future<List<StatusEntry>> _loadHistory() =>
      context.read<AdminProvider>().repository.history(widget.parcelId);

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  Future<void> _run(Future<String?> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    final error = await action();
    if (!mounted) return;
    setState(() {
      _saving = false;
      _history = _loadHistory();
    });
    messenger.showSnackBar(SnackBar(content: Text(error ?? 'Хадгаллаа')));
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final item = admin.byId(widget.parcelId);
    if (item == null) {
      return Scaffold(
          appBar: AppBar(), body: const MessageView('Ачаа олдсонгүй'));
    }
    final parcel = item.parcel;
    final next = parcel.status.next;
    return Scaffold(
      appBar: AppBar(title: Text(parcel.trackCode)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('${item.ownerName} · ${item.ownerPhone}'),
          Text(parcel.description),
          Text('Төлөв: ${parcel.status.label}'),
          Text('Жин: ${parcel.weight == null ? '—' : '${parcel.weight} кг'}'),
          Text('Үнэ: ${parcel.price == null ? '—' : '${parcel.price}₮'}'),
          if (canEnterWeight(parcel.status)) ...[
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _weight,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Жин (кг)'),
                validator: validateWeight,
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _saving
                  ? null
                  : () {
                      if (!_formKey.currentState!.validate()) return;
                      final weight = double.parse(_weight.text);
                      _run(() => admin.setWeight(parcel.id, weight));
                    },
              child: const Text('Жин хадгалах'),
            ),
          ],
          if (next != null) ...[
            const SizedBox(height: 8),
            FilledButton(
              onPressed:
                  _saving ? null : () => _run(() => admin.advance(parcel.id)),
              child: Text('«${next.label}» болгох'),
            ),
          ],
          const Divider(height: 32),
          HistoryList(_history),
        ],
      ),
    );
  }
}
