import 'package:sqflite/sqflite.dart';

import '../models/app_user.dart';
import 'app_database.dart';
import 'password_hasher.dart';

class DuplicatePhoneException implements Exception {}

abstract class UserRepository {
  Future<AppUser?> findById(int id);
  Future<AppUser?> login(String phone, String password);
  Future<AppUser> register(String name, String phone, String password);
}

class SqliteUserRepository implements UserRepository {
  SqliteUserRepository(this._database);

  final AppDatabase _database;

  @override
  Future<AppUser?> findById(int id) async {
    final db = await _database.database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  @override
  Future<AppUser?> login(String phone, String password) async {
    final db = await _database.database;
    final rows =
        await db.query('users', where: 'phone = ?', whereArgs: [phone]);
    if (rows.isEmpty) return null;
    final row = rows.first;
    final hash = hashPassword(password, row['salt'] as String);
    return hash == row['password_hash'] ? AppUser.fromMap(row) : null;
  }

  @override
  Future<AppUser> register(String name, String phone, String password) async {
    final db = await _database.database;
    final salt = generateSalt();
    try {
      final id = await db.insert('users', {
        'name': name,
        'phone': phone,
        'password_hash': hashPassword(password, salt),
        'salt': salt,
        'role': UserRole.customer.name,
      });
      return AppUser(
          id: id, name: name, phone: phone, role: UserRole.customer);
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) throw DuplicatePhoneException();
      rethrow;
    }
  }
}
