import 'package:flutter/foundation.dart';

import '../data/parcel_repository.dart';
import '../models/parcel.dart';
import '../models/rules.dart';

class ParcelProvider extends ChangeNotifier {
  ParcelProvider(this.repository);

  final ParcelRepository repository;

  List<Parcel> items = [];
  bool loading = true;
  String? error;
  int? _userId;

  int get total => unpaidTotal(items);

  Parcel? byId(int id) {
    for (final p in items) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> load(int userId) async {
    // Өөр хэрэглэгч нэвтэрсэн бол өмнөх жагсаалтыг харуулахгүй.
    if (_userId != userId) items = [];
    _userId = userId;
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await repository.listForUser(userId);
    } catch (e) {
      debugPrint('$e');
      error = 'Жагсаалт ачаалж чадсангүй';
    }
    loading = false;
    notifyListeners();
  }

  /// existing байхгүй бол шинээр нэмнэ. Амжилттай бол null.
  Future<String?> save(int userId, String trackCode, String description,
          {Parcel? existing}) =>
      _change(
          userId,
          () => existing == null
              ? repository.add(userId, trackCode, description)
              : repository.update(existing, trackCode, description));

  Future<String?> delete(Parcel parcel) =>
      _change(parcel.userId, () => repository.delete(parcel));

  Future<String?> _change(int userId, Future<void> Function() action) async {
    try {
      await action();
    } on DuplicateTrackCodeException {
      return 'Энэ трак код бүртгэлтэй байна';
    } catch (e) {
      debugPrint('$e');
      return 'Үйлдэл амжилтгүй боллоо';
    }
    await load(userId);
    return null;
  }
}
