import 'package:flutter_test/flutter_test.dart';
import 'package:fon_getiri_app/app.dart';

void main() {
  testWidgets('App renders without error', (WidgetTester tester) async {
    await tester.pumpWidget(const FonGetiriApp());
    expect(find.text('Fon Cuzdanim'), findsOneWidget);
  });
}
