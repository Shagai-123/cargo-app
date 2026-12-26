import 'parcel.dart';
import 'parcel_status.dart';

/// Админд харуулах ачаа, эзний мэдээлэлтэй.
class AdminParcel {
  const AdminParcel({
    required this.parcel,
    required this.ownerName,
    required this.ownerPhone,
  });

  final Parcel parcel;
  final String ownerName;
  final String ownerPhone;

  factory AdminParcel.fromMap(Map<String, Object?> map) => AdminParcel(
        parcel: Parcel.fromMap(map),
        ownerName: map['owner_name'] as String,
        ownerPhone: map['owner_phone'] as String,
      );
}

/// Трак код эсвэл эзний утсаар хайж, төлвөөр шүүнэ.
List<AdminParcel> filterParcels(
  List<AdminParcel> items, {
  String query = '',
  ParcelStatus? status,
}) {
  final q = query.trim().toUpperCase();
  return items
      .where((a) =>
          (status == null || a.parcel.status == status) &&
          (a.parcel.trackCode.contains(q) || a.ownerPhone.contains(q)))
      .toList();
}
