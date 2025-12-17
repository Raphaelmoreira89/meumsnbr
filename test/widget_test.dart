// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:msnbr/main.dart';

void main() {
  testWidgets('MSNBR login page smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MsnApp());

    // Verify that our login page shows the app title.
    expect(find.text('MSN Messenger BR'), findsOneWidget);
    expect(find.text('Número do Celular:'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
  });
}
