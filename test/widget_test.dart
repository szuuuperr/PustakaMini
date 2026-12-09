import 'package:flutter_test/flutter_test.dart';

import 'package:pustaka_mini/main.dart';

void main() {
  testWidgets('PustakaApp navigates from Splash to Login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PustakaApp());

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsWidgets);
  });
}
