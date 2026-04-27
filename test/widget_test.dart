import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:academy_flutter/src/app.dart';

void main() {
  testWidgets('shows academy login screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const AcademyApp());

    // Splash is shown for a short minimum duration during bootstrap.
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    expect(find.text('Academy'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
