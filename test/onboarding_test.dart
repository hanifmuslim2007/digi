import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:digi/pages/onboarding_page.dart';
import 'package:digi/widgets/diskon_game_logo.dart';
import 'package:digi/widgets/onboarding_illustration.dart';

Widget _app({VoidCallback? onGetStarted, VoidCallback? onAlreadyHaveAccount}) {
  return MaterialApp(
    home: OnboardingPage(
      onGetStarted: onGetStarted,
      onAlreadyHaveAccount: onAlreadyHaveAccount,
    ),
  );
}

void _aturUkuran(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
}

void main() {
  testWidgets('shows brand, headline, copy, buttons, and terms', (
    tester,
  ) async {
    _aturUkuran(tester, const Size(390, 844));
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.byType(DiskonGameLogo), findsOneWidget);
    expect(find.byType(OnboardingIllustration), findsOneWidget);
    expect(find.text('Your Games. Better Prices.'), findsOneWidget);
    expect(
      find.text(
        'Discover amazing game deals, track price drops, and never '
        'miss your favorite games at the best prices.',
      ),
      findsOneWidget,
    );
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('I Already Have an Account'), findsOneWidget);
    expect(
      find.textContaining('By continuing, you agree to our'),
      findsOneWidget,
    );
    expect(find.textContaining('Terms of Service'), findsWidgets);
    expect(find.textContaining('Privacy Policy'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('both buttons have the same width', (tester) async {
    _aturUkuran(tester, const Size(390, 844));
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final primary = tester.getSize(
      find.widgetWithText(FilledButton, 'Get Started'),
    );
    final secondary = tester.getSize(
      find.widgetWithText(FilledButton, 'I Already Have an Account'),
    );

    expect(primary.width, secondary.width);
    expect(primary.height, greaterThanOrEqualTo(56));
  });

  testWidgets('buttons invoke their callbacks', (tester) async {
    _aturUkuran(tester, const Size(390, 844));
    addTearDown(tester.view.reset);

    var getStartedTaps = 0;
    var loginTaps = 0;
    await tester.pumpWidget(
      _app(
        onGetStarted: () => getStartedTaps++,
        onAlreadyHaveAccount: () => loginTaps++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Get Started'));
    await tester.pump();
    expect(getStartedTaps, 1);
    expect(loginTaps, 0);

    await tester.tap(find.text('I Already Have an Account'));
    await tester.pump();
    expect(loginTaps, 1);
  });

  testWidgets('no overflow on small to large phone sizes', (tester) async {
    addTearDown(tester.view.reset);
    const sizes = [
      Size(320, 568),
      Size(320, 480),
      Size(360, 640),
      Size(390, 844),
      Size(430, 932),
    ];

    for (final size in sizes) {
      _aturUkuran(tester, size);
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      expect(find.text('Your Games. Better Prices.'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
      expect(find.text('I Already Have an Account'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'overflow at $size');
    }
  });
}
