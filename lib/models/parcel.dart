import 'parcel_status.dart';

class Parcel {
  const Parcel({
    required this.id,
    required this.userId,
    required this.trackCode,
    required this.description,
    required this.status,
    required this.createdAt,
    this.weight,
    this.price,
  });

  final int id;
  final int userId;
  final String trackCode;
  final String description;
  final ParcelStatus status;
  final DateTime createdAt;
  final double? weight;
  final int? price;

  factory Parcel.fromMap(Map<String, Object?> map) => Parcel(
        id: map['id'] as int,
        userId: map['user_id'] as int,
        trackCode: map['track_code'] as String,
        description: map['description'] as String,
        status: ParcelStatus.values.byName(map['status'] as String),
        createdAt: DateTime.parse(map['created_at'] as String),
        weight: (map['weight'] as num?)?.toDouble(),
        price: map['price'] as int?,
      );
}

/// Төлөвийн түүхийн нэг мөр.
class StatusEntry {
  const StatusEntry({required this.status, required this.changedAt});

  final ParcelStatus status;
  final DateTime changedAt;

  factory StatusEntry.fromMap(Map<String, Object?> map) => StatusEntry(
        status: ParcelStatus.values.byName(map['status'] as String),
        changedAt: DateTime.parse(map['changed_at'] as String),
      );
}
