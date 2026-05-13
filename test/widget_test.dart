import 'package:flutter_test/flutter_test.dart';
import 'package:mymoney_app/main.dart';

void main() {
  testWidgets('App loads login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyMoneyApp());
    expect(find.text('MyMoney'), findsOneWidget);
  });
}