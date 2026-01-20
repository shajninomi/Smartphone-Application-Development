import 'package:flutter_test/flutter_test.dart';

import 'package:plan_and_done/main.dart';
import 'package:plan_and_done/screens/splash_screen.dart';

void main() {
  testWidgets('App should show splash screen first', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp());
    await tester.pump();

    // Verify that the splash screen is shown first
    expect(find.byType(SplashScreen), findsOneWidget);
  });
}
