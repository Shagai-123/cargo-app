import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/user_repository.dart';
import '../models/app_user.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  static const _key = 'userId';

  final UserRepository _repository;

  AppUser? user;
  bool ready = false;
  bool busy = false;

  /// Апп нээгдэхэд өмнөх нэвтрэлтийг сэргээнэ.
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getInt(_key);
      if (id != null) user = await _repository.findById(id);
    } catch (e) {
      debugPrint('Нэвтрэлт сэргээж чадсангүй: $e');
    }
    ready = true;
    notifyListeners();
  }

  /// Амжилттай бол null, үгүй бол алдааны мессеж.
  Future<String?> login(String phone, String password) => _run(() async {
        final found = await _repository.login(phone, password);
        if (found == null) return 'Утас эсвэл нууц үг буруу';
        await _signIn(found);
        return null;
      });

  Future<String?> register(String name, String phone, String password) =>
      _run(() async {
        try {
          await _signIn(await _repository.register(name, phone, password));
          return null;
        } on DuplicatePhoneException {
          return 'Энэ утас бүртгэлтэй байна';
        }
      });

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    user = null;
    notifyListeners();
  }

  Future<void> _signIn(AppUser found) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, found.id);
    user = found;
  }

  Future<String?> _run(Future<String?> Function() action) async {
    busy = true;
    notifyListeners();
    try {
      return await action();
    } catch (e) {
      debugPrint('$e');
      return 'Алдаа гарлаа. Дахин оролдоно уу';
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
