import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nabadwip_darshan/app.dart';
import 'package:nabadwip_darshan/features/auth/login_screen.dart';
import 'package:nabadwip_darshan/features/shell/app_shell.dart';
import 'fake_auth_service.dart';

void main() {
  // Fixed pumps: the Home screen may animate continuously.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('signed out shows Login, signed in shows AppShell', (tester) async {
    final auth = FakeAuthService();
    await tester.pumpWidget(NabadwipDarshanApp(authService: auth));
    await settle(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);

    auth.emit(testUser);
    await settle(tester);
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('delete account asks first, then returns to Login', (tester) async {
    final auth = FakeAuthService(testUser);
    await tester.pumpWidget(NabadwipDarshanApp(authService: auth));
    await settle(tester);
    await tester.tap(find.text('Settings'));
    await settle(tester);
    expect(find.text('test@example.com'), findsOneWidget);

    await tester.ensureVisible(find.text('Delete account'));
    await settle(tester);
    await tester.tap(find.text('Delete account'));
    await settle(tester);
    expect(auth.deleteCalls, 0);
    await tester.tap(find.byKey(const Key('confirm_delete')));
    await settle(tester);
    expect(auth.deleteCalls, 1);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
