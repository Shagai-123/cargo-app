import 'package:flutter/material.dart';

import '../models/parcel.dart';
import 'message_view.dart';

/// Төлөвийн түүх.
class HistoryList extends StatelessWidget {
  const HistoryList(this.history, {super.key});

  final Future<List<StatusEntry>> history;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<StatusEntry>>(
      future: history,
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
                subtitle: Text(e.changedAt.toString().substring(0, 16)),
              ),
          ],
        );
      },
    );
  }
}
