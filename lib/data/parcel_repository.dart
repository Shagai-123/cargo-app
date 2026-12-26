import 'package:sqflite/sqflite.dart';

import '../models/parcel.dart';
import '../models/parcel_status.dart';
import 'app_database.dart';

class DuplicateTrackCodeException implements Exception {}

abstract class ParcelRepository {
  Future<List<Parcel>> listForUser(int userId);
  Future<List<StatusEntry>> history(int parcelId);
  Future<void> add(int userId, String trackCode, String description);
  Future<void> update(Parcel parcel, String trackCode, String description);
  Future<void> delete(Parcel parcel);
}

class SqliteParcelRepository implements ParcelRepository {
  SqliteParcelRepository(this._database);

  /// Зөвхөн эзний, «Бүртгүүлсэн» төлөвтэй мөрийг өөрчилнө.
  static const _editable = 'id = ? AND user_id = ? AND status = ?';

  final AppDatabase _database;

  List<Object> _editableArgs(Parcel p) =>
      [p.id, p.userId, ParcelStatus.registered.name];

  @override
  Future<List<Parcel>> listForUser(int userId) async {
    final db = await _database.database;
    final rows = await db.query('parcels',
        where: 'user_id = ?', whereArgs: [userId], orderBy: 'id DESC');
    return rows.map(Parcel.fromMap).toList();
  }

  @override
  Future<List<StatusEntry>> history(int parcelId) async {
    final db = await _database.database;
    final rows = await db.query('status_history',
        where: 'parcel_id = ?', whereArgs: [parcelId], orderBy: 'id');
    return rows.map(StatusEntry.fromMap).toList();
  }

  @override
  Future<void> add(int userId, String trackCode, String description) async {
    final db = await _database.database;
    final now = DateTime.now().toIso8601String();
    final status = ParcelStatus.registered.name;
    await _guardDuplicate(() => db.transaction((txn) async {
          final id = await txn.insert('parcels', {
            'user_id': userId,
            'track_code': trackCode.toUpperCase(),
            'description': description,
            'status': status,
            'created_at': now,
          });
          await txn.insert('status_history',
              {'parcel_id': id, 'status': status, 'changed_at': now});
        }));
  }

  @override
  Future<void> update(
      Parcel parcel, String trackCode, String description) async {
    final db = await _database.database;
    await _guardDuplicate(() async {
      final count = await db.update(
        'parcels',
        {'track_code': trackCode.toUpperCase(), 'description': description},
        where: _editable,
        whereArgs: _editableArgs(parcel),
      );
      if (count == 0) throw StateError('Засах боломжгүй');
    });
  }

  @override
  Future<void> delete(Parcel parcel) async {
    final db = await _database.database;
    final count = await db.delete('parcels',
        where: _editable, whereArgs: _editableArgs(parcel));
    if (count == 0) throw StateError('Устгах боломжгүй');
  }

  Future<void> _guardDuplicate(Future<void> Function() action) async {
    try {
      await action();
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) throw DuplicateTrackCodeException();
      rethrow;
    }
  }
}
