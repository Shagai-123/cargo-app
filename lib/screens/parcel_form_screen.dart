import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/parcel.dart';
import '../models/rules.dart';
import '../providers/auth_provider.dart';
import '../providers/parcel_provider.dart';

class ParcelFormScreen extends StatefulWidget {
  const ParcelFormScreen({super.key, this.parcel});

  /// null бол шинэ ачаа.
  final Parcel? parcel;

  @override
  State<ParcelFormScreen> createState() => _ParcelFormScreenState();
}

class _ParcelFormScreenState extends State<ParcelFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.parcel?.trackCode);
  late final _description =
      TextEditingController(text: widget.parcel?.description);
  bool _saving = false;

  @override
  void dispose() {
    _code.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = context.read<AuthProvider>().user!;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() => _saving = true);
    final error = await context.read<ParcelProvider>().save(
        user.id, _code.text, _description.text.trim(),
        existing: widget.parcel);
    if (!mounted) return;
    setState(() => _saving = false);
    if (error == null) {
      router.go('/home');
    } else {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.parcel == null ? 'Ачаа нэмэх' : 'Ачаа засах'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Трак код'),
              validator: validateTrackCode,
            ),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Барааны тайлбар'),
              validator: validateDescription,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: const Text('Хадгалах'),
            ),
          ],
        ),
      ),
    );
  }
}
