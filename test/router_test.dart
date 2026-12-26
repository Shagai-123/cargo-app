import 'package:cargo/models/app_user.dart';
import 'package:cargo/router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const customer =
      AppUser(id: 1, name: 'Бат', phone: '99112233', role: UserRole.customer);
  const admin =
      AppUser(id: 2, name: 'Админ', phone: '99999999', role: UserRole.admin);

  String? go(AppUser? user, String location) =>
      redirectFor(ready: true, user: user, location: location);

  test('нэвтрээгүй бол login руу', () {
    expect(go(null, '/home'), '/login');
    expect(go(null, '/admin'), '/login');
    expect(go(null, '/register'), isNull);
  });

  test('хэрэглэгч админы зам руу орохгүй', () {
    expect(go(customer, '/admin'), '/home');
    expect(go(customer, '/home'), isNull);
  });

  test('админ өөрийн нүүр рүү очно', () {
    expect(go(admin, '/login'), '/admin');
    expect(go(admin, '/admin'), isNull);
  });
}
