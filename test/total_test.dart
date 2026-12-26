import 'package:cargo/models/parcel.dart';
import 'package:cargo/models/parcel_status.dart';
import 'package:cargo/models/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Parcel parcel(ParcelStatus status, int? price) => Parcel(
        id: 1,
        userId: 1,
        trackCode: 'AB123456',
        description: 'Гутал',
        status: status,
        createdAt: DateTime(2026),
        price: price,
      );

  test('нийт төлбөрт олгосон ачаа орохгүй', () {
    final total = unpaidTotal([
      parcel(ParcelStatus.registered, null),
      parcel(ParcelStatus.arrived, 5000),
      parcel(ParcelStatus.delivered, 9000),
    ]);
    expect(total, 5000);
  });
}
