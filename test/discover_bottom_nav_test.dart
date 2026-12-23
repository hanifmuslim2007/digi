import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:digi/config/app_theme.dart';
import 'package:digi/widgets/discover_bottom_nav.dart';

const _icons = [
  Icons.home_outlined,
  Icons.favorite_border,
  Icons.explore_outlined,
  Icons.person_outline,
];

// Label semantik tetap ada untuk aksesibilitas, walau tidak digambar
// sebagai teks pada layar.
const _labels = ['Home', 'Wishlist', 'Explore', 'Profile'];

Widget _host({
  int selectedIndex = 0,
  ThemeMode themeMode = ThemeMode.dark,
  bool withFab = false,
  VoidCallback? onHome,
  VoidCallback? onWishlist,
  VoidCallback? onExplore,
  VoidCallback? onProfile,
}) {
  return MaterialApp(
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: themeMode,
    home: Scaffold(
      extendBody: true,
      body: const ColoredBox(color: Color(0xFF808080)),
      floatingActionButton: withFab
          ? FloatingActionButton(onPressed: () {}, child: const Icon(Icons.add))
          : null,
      bottomNavigationBar: DiscoverBottomNav(
        selectedIndex: selectedIndex,
        onHome: onHome,
        onWishlist: onWishlist,
        onExplore: onExplore,
        onProfile: onProfile,
      ),
    ),
  );
}

void _setScreen(
  WidgetTester tester, {
  double width = 390,
  double height = 844,
  double bottomInset = 0,
}) {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, height);
  tester.view.padding = FakeViewPadding(bottom: bottomInset);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.view.resetPadding();
  });
}

List<Offset> _iconCenters(WidgetTester tester) {
  return [for (final icon in _icons) tester.getCenter(find.byIcon(icon))];
}

void main() {
  testWidgets('keempat item simetris pada setiap active state (dark)', (
    tester,
  ) async {
    _setScreen(tester);

    for (var selected = 0; selected < _labels.length; selected++) {
      await tester.pumpWidget(_host(selectedIndex: selected));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      for (var i = 0; i < _labels.length; i++) {
        // Tanpa teks visual dan tanpa garis indikator.
        expect(find.text(_labels[i]), findsNothing);
        expect(find.bySemanticsLabel(_labels[i]), findsOneWidget);
        expect(find.byIcon(_icons[i]), findsOneWidget);
      }
      expect(find.byType(AnimatedContainer), findsNothing);

      final centers = _iconCenters(tester);
      // Semua ikon sejajar secara vertikal.
      for (final center in centers) {
        expect(center.dy, closeTo(centers.first.dy, 0.5));
      }
      // Jarak antar pusat ikon sama: tidak ada menu yang bergeser.
      final gaps = [
        for (var i = 1; i < centers.length; i++)
          centers[i].dx - centers[i - 1].dx,
      ];
      for (final gap in gaps) {
        expect(gap, closeTo(gaps.first, 1.0));
      }

      // Ikon aktif memakai accent tema, yang lain memakai textMuted tema.
      final activeIcon = tester.widget<Icon>(find.byIcon(_icons[selected]));
      expect(activeIcon.color, AppPalette.dark.accent);
      expect(
        find.byKey(Key('nav-active-pill-${_labels[selected]}')),
        findsOneWidget,
      );
      final inactiveIndex = (selected + 1) % _labels.length;
      expect(
        find.byKey(Key('nav-active-pill-${_labels[inactiveIndex]}')),
        findsNothing,
      );
      final inactiveIcon = tester.widget<Icon>(
        find.byIcon(_icons[inactiveIndex]),
      );
      expect(inactiveIcon.color, AppPalette.dark.textMuted);
    }
  });

  testWidgets('tidak ada layout shift saat berpindah tab', (tester) async {
    _setScreen(tester);

    await tester.pumpWidget(_host(selectedIndex: 0));
    await tester.pumpAndSettle();
    final beforeCenters = _iconCenters(tester);

    await tester.pumpWidget(_host(selectedIndex: 2));
    await tester.pumpAndSettle();

    final afterCenters = _iconCenters(tester);
    for (var i = 0; i < _labels.length; i++) {
      expect(afterCenters[i].dx, closeTo(beforeCenters[i].dx, 0.5));
      expect(afterCenters[i].dy, closeTo(beforeCenters[i].dy, 0.5));
    }
  });

  testWidgets('light mode memakai aksen asli dan tidak overflow di 320dp', (
    tester,
  ) async {
    _setScreen(tester, width: 320, height: 640);

    await tester.pumpWidget(
      _host(selectedIndex: 2, themeMode: ThemeMode.light),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    for (final label in _labels) {
      expect(find.text(label), findsNothing);
    }

    final activeIcon = tester.widget<Icon>(find.byIcon(Icons.explore_outlined));
    expect(activeIcon.color, AppPalette.light.accent);
    final inactiveIcon = tester.widget<Icon>(find.byIcon(Icons.home_outlined));
    expect(inactiveIcon.color, AppPalette.light.textMuted);
  });

  testWidgets('kapsul mengambang dengan margin dan safe area yang benar', (
    tester,
  ) async {
    _setScreen(tester, bottomInset: 34);

    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    expect(find.byType(BackdropFilter), findsOneWidget);
    final capsule = tester.getRect(
      find.descendant(
        of: find.byType(DiscoverBottomNav),
        matching: find.byType(ClipRRect),
      ),
    );
    expect(capsule.height, DiscoverBottomNav.capsuleHeight);
    expect(capsule.left, DiscoverBottomNav.horizontalMargin);
    expect(capsule.right, 390 - DiscoverBottomNav.horizontalMargin);
    // Tepi bawah kapsul berada tepat satu gap di atas safe area bawah.
    expect(
      844 - capsule.bottom,
      closeTo(34 + DiscoverBottomNav.floatingBottomGap, 1.0),
    );

    final context = tester.element(find.byType(DiscoverBottomNav));
    expect(
      DiscoverBottomNav.contentBottomPadding(context),
      34 +
          DiscoverBottomNav.floatingBottomGap +
          DiscoverBottomNav.capsuleHeight +
          20,
    );
  });

  testWidgets('kapsul dibatasi lebar maksimum pada tablet', (tester) async {
    _setScreen(tester, width: 800, height: 1280);

    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    final capsule = tester.getRect(
      find.descendant(
        of: find.byType(DiscoverBottomNav),
        matching: find.byType(ClipRRect),
      ),
    );
    expect(capsule.width, DiscoverBottomNav.maxCapsuleWidth);
    expect(
      capsule.left,
      closeTo((800 - DiscoverBottomNav.maxCapsuleWidth) / 2, 1.0),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('FAB tidak bertabrakan dengan kapsul navigasi', (tester) async {
    _setScreen(tester);

    await tester.pumpWidget(_host(withFab: true));
    await tester.pumpAndSettle();

    final fabRect = tester.getRect(find.byType(FloatingActionButton));
    final capsule = tester.getRect(
      find.descendant(
        of: find.byType(DiscoverBottomNav),
        matching: find.byType(ClipRRect),
      ),
    );
    expect(fabRect.bottom, lessThanOrEqualTo(capsule.top));
  });

  testWidgets('tap pada item memanggil callback yang benar', (tester) async {
    _setScreen(tester);
    var wishlistTaps = 0;
    var exploreTaps = 0;
    var profileTaps = 0;

    await tester.pumpWidget(
      _host(
        onWishlist: () => wishlistTaps++,
        onExplore: () => exploreTaps++,
        onProfile: () => profileTaps++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.explore_outlined));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pump();

    expect(wishlistTaps, 1);
    expect(exploreTaps, 1);
    expect(profileTaps, 1);
  });
}
