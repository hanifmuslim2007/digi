import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:digi/config/app_theme.dart';
import 'package:digi/widgets/discover_bottom_nav.dart';

const _icons = [
  Icons.home_outlined,
  Icons.favorite_border,
  Icons.notifications_none,
  Icons.person_outline,
];

const _labels = ['Home', 'Wishlist', 'Notifikasi', 'Profile'];

Widget _host({
  int selectedIndex = 0,
  ThemeMode themeMode = ThemeMode.dark,
  bool withFab = false,
  VoidCallback? onHome,
  VoidCallback? onWishlist,
  VoidCallback? onAlerts,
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
        onAlerts: onAlerts,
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
        expect(find.text(_labels[i]), findsOneWidget);
        expect(find.byIcon(_icons[i]), findsOneWidget);
      }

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

      final indicators = tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .toList();
      expect(indicators, hasLength(4));
      for (var i = 0; i < _labels.length; i++) {
        final labelCenter = tester.getCenter(find.text(_labels[i]));
        // Label dan indikator berada tepat di tengah itemnya.
        expect(labelCenter.dx, closeTo(centers[i].dx, 1.0));
        final indicatorCenter = tester.getCenter(
          find.byType(AnimatedContainer).at(i),
        );
        expect(indicatorCenter.dx, closeTo(centers[i].dx, 1.0));
        // Baseline label semua item sama.
        expect(
          tester.getBottomLeft(find.text(_labels[i])).dy,
          closeTo(tester.getBottomLeft(find.text(_labels[0])).dy, 0.5),
        );
        // Slot indikator selalu ada; hanya item aktif yang berwarna.
        final decoration = indicators[i].decoration as BoxDecoration;
        expect(
          decoration.color,
          selected == i ? AppPalette.dark.accent : Colors.transparent,
        );
      }

      // Ikon aktif memakai accent tema, yang lain memakai textMuted tema.
      final activeIcon = tester.widget<Icon>(find.byIcon(_icons[selected]));
      expect(activeIcon.color, AppPalette.dark.accent);
      final inactiveIndex = (selected + 1) % _labels.length;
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
    final beforeLabelTops = [
      for (final label in _labels) tester.getTopLeft(find.text(label)).dy,
    ];

    await tester.pumpWidget(_host(selectedIndex: 2));
    await tester.pumpAndSettle();

    final afterCenters = _iconCenters(tester);
    for (var i = 0; i < _labels.length; i++) {
      expect(afterCenters[i].dx, closeTo(beforeCenters[i].dx, 0.5));
      expect(afterCenters[i].dy, closeTo(beforeCenters[i].dy, 0.5));
      expect(
        tester.getTopLeft(find.text(_labels[i])).dy,
        closeTo(beforeLabelTops[i], 0.5),
      );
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
      expect(find.text(label), findsOneWidget);
    }

    final activeIcon = tester.widget<Icon>(
      find.byIcon(Icons.notifications_none),
    );
    expect(activeIcon.color, AppPalette.light.accent);
    final inactiveIcon = tester.widget<Icon>(find.byIcon(Icons.home_outlined));
    expect(inactiveIcon.color, AppPalette.light.textMuted);

    // Ukuran label semua item sama pada perangkat yang sama.
    final styles = [
      for (final label in _labels) tester.widget<Text>(find.text(label)).style!,
    ];
    expect(styles, hasLength(4));
    final fontSize = styles.first.fontSize;
    for (final style in styles) {
      expect(style.fontSize, fontSize);
      expect(style.fontWeight, FontWeight.w600);
    }
    expect(styles[2].color, AppPalette.light.accent);
    expect(styles[0].color, AppPalette.light.textMuted);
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
    var profileTaps = 0;

    await tester.pumpWidget(
      _host(onWishlist: () => wishlistTaps++, onProfile: () => profileTaps++),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Wishlist'));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pump();

    expect(wishlistTaps, 1);
    expect(profileTaps, 1);
  });
}
