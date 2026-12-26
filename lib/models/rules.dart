import 'app_user.dart';
import 'parcel.dart';
import 'parcel_status.dart';

const studentLastDigit = 9;

const tariffPerKg = 2500 + 100 * studentLastDigit;
const minPrice = 3000;

int calculatePrice(double weight, {int tariff = tariffPerKg}) {
  final price = (weight * tariff).round();
  return price < minPrice ? minPrice : price;
}

bool canEnterWeight(ParcelStatus status) => status == ParcelStatus.inWarehouse;

/// Зөвхөн нэг алхам урагш. Жингүй ачаа тээвэрт гарахгүй.
bool canMoveTo(ParcelStatus from, ParcelStatus to, {double? weight}) {
  if (from.next != to) return false;
  if (to == ParcelStatus.inTransit && weight == null) return false;
  return true;
}

/// Эзэн нь, зөвхөн «Бүртгүүлсэн» төлөвт засаж устгана.
bool canEditParcel(AppUser user, Parcel parcel) =>
    !user.isAdmin &&
    parcel.userId == user.id &&
    parcel.status == ParcelStatus.registered;

// Validator-ууд: зөв бол null, буруу бол алдааны мессеж буцаана.

String? validateName(String? value) =>
    (value ?? '').trim().isEmpty ? 'Нэрээ оруулна уу' : null;

String? validatePhone(String? value) =>
    RegExp(r'^[6-9]\d{7}$').hasMatch(value ?? '')
        ? null
        : 'Утас 8 оронтой, 6–9-өөр эхэлнэ';

String? validatePassword(String? value) =>
    (value ?? '').length >= 6 ? null : 'Нууц үг хамгийн багадаа 6 тэмдэгт';

String? validateTrackCode(String? value) =>
    RegExp(r'^[A-Za-z0-9]{8,20}$').hasMatch(value ?? '')
        ? null
        : 'Трак код 8–20 латин үсэг, тоо';

String? validateWeight(String? value) {
  final weight = double.tryParse(value ?? '');
  return weight != null && weight > 0 && weight <= 1000
      ? null
      : 'Жин 0-ээс их, 1000 кг хүртэл';
}

/// Олгогдоогүй ачаануудын нийт төлбөр.
int unpaidTotal(Iterable<Parcel> parcels) => parcels
    .where((p) => p.status != ParcelStatus.delivered)
    .fold(0, (sum, p) => sum + (p.price ?? 0));

String? validateDescription(String? value) =>
    (value ?? '').trim().isEmpty ? 'Барааны тайлбар оруулна уу' : null;
