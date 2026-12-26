import 'package:cargo/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('апп нээгдэнэ', (tester) async {
    await tester.pumpWidget(const CargoApp());
    expect(find.text('Карго'), findsOneWidget);
  });
}
