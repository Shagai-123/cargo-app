import 'package:cargo/data/parcel_repository.dart';
import 'package:cargo/data/user_repository.dart';
import 'package:cargo/main.dart';
import 'package:cargo/models/app_user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeUserRepository implements UserRepository {
  @override
  Future<AppUser?> findById(int id) async => null;

  @override
  Future<AppUser?> login(String phone, String password) async => null;

  @override
  Future<AppUser> register(String name, String phone, String password) =>
      throw UnimplementedError();
}

class FakeParcelRepository extends Fake implements ParcelRepository {}

void main() {
  testWidgets('буруу нууц үгэнд мессеж харуулна', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(CargoApp(
      userRepository: FakeUserRepository(),
      parcelRepository: FakeParcelRepository(),
    ));
    await tester.pumpAndSettle();

    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), '99112233');
    await tester.enterText(fields.at(1), 'wrong-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Нэвтрэх'));
    await tester.pumpAndSettle();

    expect(find.text('Утас эсвэл нууц үг буруу'), findsOneWidget);
  });
}
