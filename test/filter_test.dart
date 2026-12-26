import 'package:cargo/models/admin_parcel.dart';
import 'package:cargo/models/parcel.dart';
import 'package:cargo/models/parcel_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  AdminParcel item(String code, String phone, ParcelStatus status) =>
      AdminParcel(
        parcel: Parcel(
          id: 1,
          userId: 1,
          trackCode: code,
          description: 'Гутал',
          status: status,
          createdAt: DateTime(2026),
        ),
        ownerName: 'Бат',
        ownerPhone: phone,
      );

  final items = [
    item('AB123456', '99112233', ParcelStatus.registered),
    item('CD789012', '88001122', ParcelStatus.arrived),
  ];

  test('хайлт ба шүүлт', () {
    expect(filterParcels(items, query: 'ab12').length, 1);
    expect(filterParcels(items, query: '8800').length, 1);
    expect(filterParcels(items, status: ParcelStatus.arrived).length, 1);
    expect(
        filterParcels(items, query: 'ab12', status: ParcelStatus.arrived),
        isEmpty);
  });
}
