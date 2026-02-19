import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:civilaura/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('End-to-end tests', () {
    testWidgets('Complete login and exam flow', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Test 1: Login Screen
      expect(find.text('CivilAura'), findsOneWidget);
      expect(find.text('Login with Phone'), findsOneWidget);

      // Enter phone number
      await tester.enterText(
        find.byKey(const Key('phone_input')),
        '+919876543210',
      );
      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();

      // Enter OTP (in real test, use test phone number)
      await tester.enterText(find.byKey(const Key('otp_input')), '123456');
      await tester.tap(find.text('Verify'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Test 2: Dashboard should be visible
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Start Quiz'), findsOneWidget);

      // Test 3: Start an exam
      await tester.tap(find.text('Start Quiz'));
      await tester.pumpAndSettle();

      // Select an exam
      await tester.tap(find.text('RCC Practice').first);
      await tester.pumpAndSettle();

      // Test 4: Answer questions
      expect(find.text('A'), findsWidgets);
      
      await tester.tap(find.text('A').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Test 5: Submit exam
      // Would need to answer all questions or navigate to last
      // await tester.tap(find.text('Submit'));
      // await tester.pumpAndSettle();

      // Test 6: Results should be visible
      // expect(find.text('Your Score'), findsOneWidget);
    });

    testWidgets('Navigation test', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to Profile
      await tester.tap(find.byIcon(Icons.person));
      await tester.pumpAndSettle();
      expect(find.text('Profile'), findsOneWidget);

      // Navigate to Leaderboard
      await tester.tap(find.byIcon(Icons.leaderboard));
      await tester.pumpAndSettle();
      expect(find.text('Leaderboard'), findsOneWidget);

      // Navigate back to Dashboard
      await tester.tap(find.byIcon(Icons.home));
      await tester.pumpAndSettle();
      expect(find.text('Dashboard'), findsOneWidget);
    });
  });
}
