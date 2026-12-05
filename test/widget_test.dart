import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexed/core/storage/token_storage.dart';
import 'package:nexed/main.dart';

void main() {
  setUp(TokenStorage.resetForTest);

  testWidgets('opens on the login screen when nobody is signed in', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    await tester.pumpWidget(const NexED());
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('SIGN IN →'), findsOneWidget);
  });

  testWidgets('opens the staff home for remembered staff', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'token',
      'user_role': 'staff',
    });
    await tester.pumpWidget(const NexED());
    await tester.pumpAndSettle();

    expect(find.text('Staff tools are coming soon.'), findsOneWidget);
  });

  testWidgets('opens the student home for a remembered student', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'token',
      'user_role': 'student',
    });
    await tester.pumpWidget(const NexED());
    await tester.pumpAndSettle();

    expect(find.text('QUICK ACTIONS'), findsOneWidget);
  });

  testWidgets('opens the employee home for a remembered employee', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'token',
      'user_role': 'employee',
    });
    await tester.pumpWidget(const NexED());
    await tester.pumpAndSettle();

    expect(find.text('Employee tools are coming soon.'), findsOneWidget);
  });

  testWidgets('a stored role the app does not know opens login', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'token',
      'user_role': 'doctor',
    });
    await tester.pumpWidget(const NexED());
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('"Forgot?" explains how to reset the password', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    await tester.pumpWidget(const NexED());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Forgot?'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot your password?'), findsOneWidget);
  });
}
