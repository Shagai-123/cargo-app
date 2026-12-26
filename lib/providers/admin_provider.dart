import 'package:flutter/foundation.dart';

import '../data/parcel_repository.dart';
import '../models/admin_parcel.dart';
import '../models/parcel_status.dart';

class AdminProvider extends ChangeNotifier {
  AdminProvider(this.repository);

  final ParcelRepository repository;

  List<AdminParcel> items = [];
  bool loading = true;
  String? error;
  String query = '';
  ParcelStatus? filter;

  List<AdminParcel> get visible =>
      filterParcels(items, query: query, status: filter);

  int count(ParcelStatus status) =>
      items.where((a) => a.parcel.status == status).length;

  AdminParcel? byId(int id) {
    for (final a in items) {
      if (a.parcel.id == id) return a;
    }
    return null;
  }

  void search(String value) {
    query = value;
    notifyListeners();
  }

  void toggleFilter(ParcelStatus status) {
    filter = filter == status ? null : status;
    notifyListeners();
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await repository.listAll();
    } catch (e) {
      debugPrint('$e');
      error = 'Жагсаалт ачаалж чадсангүй';
    }
    loading = false;
    notifyListeners();
  }

  Future<String?> setWeight(int id, double weight) =>
      _change(() => repository.setWeight(id, weight));

  Future<String?> advance(int id) => _change(() => repository.advance(id));

  Future<String?> _change(Future<void> Function() action) async {
    try {
      await action();
    } on RuleException catch (e) {
      return e.message;
    } catch (e) {
      debugPrint('$e');
      return 'Үйлдэл амжилтгүй боллоо';
    }
    await load();
    return null;
  }
}
