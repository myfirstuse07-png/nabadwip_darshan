import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nabadwip_darshan/features/auth/login_hero.dart';
import 'package:nabadwip_darshan/features/auth/login_screen.dart';
import 'fake_auth_service.dart';

void main() {
  Future<void> open(WidgetTester tester, Size size, FakeAuthService auth,
      {double top = 24, double bottom = 24}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.view.padding = FakeViewPadding(top: top, bottom: bottom);
    tester.view.viewPadding = FakeViewPadding(top: top, bottom: bottom);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: LoginScreen(service: auth)));
    await tester.pumpAndSettle();
  }

  const sizes = [
    Size(360, 640), Size(360, 780), Size(360, 800),
    Size(393, 851), Size(412, 915), Size(430, 932),
  ];
  for (final size in sizes) {
    for (final insets in const [(0.0, 0.0), (24.0, 24.0), (48.0, 48.0)]) {
      testWidgets('hero fits at $size, insets $insets', (tester) async {
        await open(tester, size, FakeAuthService(), top: insets.$1, bottom: insets.$2);
        final art = tester.getRect(find.byKey(const Key('hero_art')));
        final icons = tester.getRect(find.byKey(const Key('hero_icon_row')));
        final sheet = tester.getRect(find.byKey(const Key('login_sheet')));
        expect(icons.bottom, lessThanOrEqualTo(sheet.top + .5));
        expect(art.top + art.height * LoginHero.logoTop, greaterThanOrEqualTo(insets.$1 - .5));
        expect(art.width / art.height, closeTo(LoginHero.aspect, .001));
        expect(art.left, greaterThanOrEqualTo(-.5));
        expect(art.right, lessThanOrEqualTo(size.width + .5));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('shows texts and button', (tester) async {
    await open(tester, const Size(393, 851), FakeAuthService());
    for (final text in [
      'Continue with Google',
      'By continuing you agree to our',
      'Terms of Service',
      'Privacy Policy',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('unconfigured link shows a message', (tester) async {
    await open(tester, const Size(393, 851), FakeAuthService());
    await tester.tap(find.text('Privacy Policy'));
    await tester.pump();
    expect(find.text('Link not configured yet'), findsOneWidget);
  });

  testWidgets('double tap starts one sign-in and shows a spinner', (tester) async {
    final auth = FakeAuthService()..pendingSignIn = Completer<void>();
    await open(tester, const Size(393, 851), auth);
    await tester.tap(find.byKey(const Key('google_button')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('google_button')));
    await tester.pump();
    expect(auth.signInCalls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    auth.pendingSignIn!.complete();
    await tester.pumpAndSettle();
  });
}
