import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:digi/config/brand_colors.dart';
import 'package:digi/pages/onboarding_page.dart';
import 'package:digi/pages/splash_page.dart';
import 'package:digi/providers/auth_provider.dart';
import 'package:digi/widgets/diskon_game_logo.dart';

class _FakeAuthProvider extends AuthProvider {
  @override
  Future<void> initialize() async {}

  @override
  bool get isLoggedIn => false;
}

Widget _buildSplashApp({Key? key, bool disableAnimations = false}) {
  return ChangeNotifierProvider<AuthProvider>(
    key: key,
    create: (_) => _FakeAuthProvider(),
    child: MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: const SplashPage(),
      ),
    ),
  );
}

void main() {
  testWidgets('renders white unboxed mark, white indicator, and mesh backdrop', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_buildSplashApp());
    await tester.pump(const Duration(milliseconds: 950));

    final logo = tester.widget<DiskonGameLogo>(find.byType(DiskonGameLogo));
    expect(logo.onDark, isFalse);
    expect(logo.markColor, DiskonGameColors.white);
    expect(logo.wordmarkColor, DiskonGameColors.white);
    expect(logo.darkMarkBorderColor, isNull);
    expect(
      find.image(const AssetImage('assets/brand/digi_mark_320.png')),
      findsOneWidget,
    );

    final progress = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(progress.color, DiskonGameColors.white);
    expect(progress.semanticsLabel, 'Memuat aplikasi');

    expect(find.byType(CustomPaint), findsWidgets);
    expect(tester.takeException(), isNull);

    // Selesaikan timer splash agar tidak ada timer tertinggal saat test selesai.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingPage), findsOneWidget);
  });

  testWidgets('respects disableAnimations (prefers-reduced-motion)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_buildSplashApp(disableAnimations: true));
    await tester.pump();

    final fadeWidgets = tester.widgetList<FadeTransition>(
      find.byType(FadeTransition),
    );
    for (final fade in fadeWidgets) {
      expect(fade.opacity.value, 1.0);
    }

    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();
  });

  testWidgets('no overflow across phone, tablet, and landscape viewports', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    const sizes = [
      Size(320, 480),
      Size(360, 640),
      Size(390, 844),
      Size(640, 320),
      Size(800, 1280),
    ];

    for (final size in sizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(_buildSplashApp(key: ValueKey(size)));
      await tester.pump(const Duration(milliseconds: 950));

      expect(find.byType(DiskonGameLogo), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'overflow at $size');

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
    }
  });
}
