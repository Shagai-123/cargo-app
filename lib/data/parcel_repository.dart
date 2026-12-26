import 'package:sqflite/sqflite.dart';

import '../models/admin_parcel.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import '../models/rules.dart';
import 'app_database.dart';

class DuplicateTrackCodeException implements Exception {}

/// Системийн дүрэм зөрчсөн үед.
class RuleException implements Exception {
  RuleException(this.message);

  final String message;
}

abstract class ParcelRepository {
  Future<List<AdminParcel>> listAll();
  Future<void> setWeight(int parcelId, double weight);
  Future<void> advance(int parcelId);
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

  @override
  Future<List<AdminParcel>> listAll() async {
    final db = await _database.database;
    final rows = await db.rawQuery('''
      SELECT p.*, u.name AS owner_name, u.phone AS owner_phone
      FROM parcels p JOIN users u ON u.id = p.user_id
      ORDER BY p.id DESC''');
    return rows.map(AdminParcel.fromMap).toList();
  }

  @override
  Future<void> setWeight(int parcelId, double weight) async {
    final db = await _database.database;
    await db.transaction((txn) async {
      final parcel = await _find(txn, parcelId);
      if (!canEnterWeight(parcel.status)) {
        throw RuleException('Жинг зөвхөн агуулахад бүртгэнэ');
      }
      if (validateWeight('$weight') case final message?) {
        throw RuleException(message);
      }
      await txn.update(
        'parcels',
        {'weight': weight, 'price': calculatePrice(weight)},
        where: 'id = ?',
        whereArgs: [parcelId],
      );
    });
  }

  /// Төлөв ба түүхийг нэг transaction-д бичнэ.
  @override
  Future<void> advance(int parcelId) async {
    final db = await _database.database;
    await db.transaction((txn) async {
      final parcel = await _find(txn, parcelId);
      final next = parcel.status.next;
      if (next == null) throw RuleException('Ачаа аль хэдийн олгогдсон');
      if (!canMoveTo(parcel.status, next, weight: parcel.weight)) {
        throw RuleException('Эхлээд жинг бүртгэнэ үү');
      }
      await txn.update('parcels', {'status': next.name},
          where: 'id = ?', whereArgs: [parcelId]);
      await txn.insert('status_history', {
        'parcel_id': parcelId,
        'status': next.name,
        'changed_at': DateTime.now().toIso8601String(),
      });
    });
  }

  Future<Parcel> _find(Transaction txn, int id) async {
    final rows =
        await txn.query('parcels', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) throw RuleException('Ачаа олдсонгүй');
    return Parcel.fromMap(rows.first);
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
