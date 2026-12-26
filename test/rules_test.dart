import 'package:cargo/models/app_user.dart';
import 'package:cargo/models/parcel.dart';
import 'package:cargo/models/parcel_status.dart';
import 'package:cargo/models/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const owner =
      AppUser(id: 1, name: 'Бат', phone: '99112233', role: UserRole.customer);
  Parcel parcel(ParcelStatus status, {int userId = 1}) => Parcel(
        id: 1,
        userId: userId,
        trackCode: 'AB123456',
        description: 'Гутал',
        status: status,
        createdAt: DateTime(2026),
      );

  test('үнэ: жин × тариф, дугуйлна', () {
    expect(calculatePrice(2.5, tariff: 2500), 6250);
    expect(calculatePrice(1.234, tariff: 2500), 3085);
  });

  test('үнэ: доод үнэ 3000', () {
    expect(calculatePrice(0.5, tariff: 2500), 3000);
  });

  test('төлөв: алгасах, буцаах боломжгүй', () {
    expect(
        canMoveTo(ParcelStatus.registered, ParcelStatus.inWarehouse), isTrue);
    expect(
        canMoveTo(ParcelStatus.registered, ParcelStatus.inTransit), isFalse);
    expect(
        canMoveTo(ParcelStatus.arrived, ParcelStatus.inTransit), isFalse);
  });

  test('төлөв: жингүй бол тээвэрт гарахгүй', () {
    const from = ParcelStatus.inWarehouse;
    const to = ParcelStatus.inTransit;
    expect(canMoveTo(from, to), isFalse);
    expect(canMoveTo(from, to, weight: 1), isTrue);
  });

  test('validator: утас', () {
    expect(validatePhone('99112233'), isNull);
    expect(validatePhone('19112233'), isNotNull);
    expect(validatePhone('9911223'), isNotNull);
  });

  test('validator: трак код', () {
    expect(validateTrackCode('ab123456'), isNull);
    expect(validateTrackCode('AB12'), isNotNull);
    expect(validateTrackCode('АБ123456'), isNotNull);
  });

  test('validator: жин, нууц үг', () {
    expect(validateWeight('1000'), isNull);
    expect(validateWeight('0'), isNotNull);
    expect(validateWeight('1000.1'), isNotNull);
    expect(validatePassword('12345'), isNotNull);
  });

  test('эрх: зөвхөн эзэн, «Бүртгүүлсэн» төлөвт засна', () {
    expect(canEditParcel(owner, parcel(ParcelStatus.registered)), isTrue);
    expect(canEditParcel(owner, parcel(ParcelStatus.inWarehouse)), isFalse);
    expect(canEditParcel(owner, parcel(ParcelStatus.registered, userId: 2)),
        isFalse);
  });
}
