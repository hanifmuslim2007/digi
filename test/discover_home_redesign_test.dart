import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:digi/config/app_theme.dart';
import 'package:digi/models/promo_game.dart';
import 'package:digi/pages/alerts_page.dart';
import 'package:digi/pages/discover_page.dart';
import 'package:digi/pages/profile_page.dart';
import 'package:digi/providers/auth_provider.dart';
import 'package:digi/providers/promo_game_provider.dart';
import 'package:digi/providers/realtime_promo_provider.dart';
import 'package:digi/providers/theme_mode_provider.dart';
import 'package:digi/providers/wishlist_provider.dart';
import 'package:digi/services/promo_game_service.dart';
import 'package:digi/widgets/discover_bottom_nav.dart';
import 'package:digi/widgets/discover_header.dart';

class _FakePromoGameService extends PromoGameService {
  _FakePromoGameService(this._fixtures);

  final List<PromoGame> _fixtures;

  @override
  Future<List<PromoGame>> fetchPromos({
    String query = '',
    String platform = '',
  }) async {
    return _fixtures;
  }
}

class _FakeRealtimePromoProvider extends RealtimePromoProvider {
  _FakeRealtimePromoProvider({this.unread = 0});

  final int unread;

  @override
  int get notificationCount => unread;

  @override
  void connect() {}
}

class _FakeAuthProvider extends AuthProvider {
  _FakeAuthProvider({this.nama = 'Alice', this.notificationsResult});

  final String nama;
  final ({List<Map<String, dynamic>> rows, String? error})? notificationsResult;

  @override
  String? get displayName => nama;

  @override
  Future<({List<Map<String, dynamic>> rows, String? error})>
  fetchMyNotificationsResult() async {
    return notificationsResult ?? await super.fetchMyNotificationsResult();
  }
}

PromoGame _promo(int id, String nama) {
  return PromoGame(
    idPromo: id,
    namaGame: nama,
    platform: 'PC',
    hargaAwal: 600000,
    hargaDiskon: 240000,
    gambarGame: '',
    batasPromo: DateTime(2030, 1, 1),
    statusPromo: 'aktif',
    genre: 'RPG',
    deskripsi: 'Promo $nama',
    toko: 'Steam',
  );
}

Widget _buildHome({
  required ThemeMode themeMode,
  int notificationCount = 0,
  String nama = 'Alice',
  ({List<Map<String, dynamic>> rows, String? error})? notificationsResult,
}) {
  final fixtures = [
    _promo(1, 'Elden Ring'),
    _promo(2, 'Hades II'),
    _promo(3, 'Cyberpunk 2077'),
  ];

  return MultiProvider(
    providers: [
      ChangeNotifierProvider<PromoGameProvider>(
        create: (_) =>
            PromoGameProvider(service: _FakePromoGameService(fixtures))
              ..loadPromos(),
      ),
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => _FakeAuthProvider(
          nama: nama,
          notificationsResult: notificationsResult,
        ),
      ),
      ChangeNotifierProvider<ThemeModeProvider>(
        create: (_) => ThemeModeProvider(initialMode: themeMode),
      ),
      ChangeNotifierProvider<RealtimePromoProvider>(
        create: (_) => _FakeRealtimePromoProvider(unread: notificationCount),
      ),
      ChangeNotifierProvider<WishlistProvider>(
        create: (_) => WishlistProvider(),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const DiscoverPage(),
    ),
  );
}

void _setScreen(
  WidgetTester tester, {
  double width = 390,
  double height = 844,
}) {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, height);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('dark mode memakai #0B0720, header tanpa level, dan nav tint', (
    tester,
  ) async {
    _setScreen(tester);
    await tester.pumpWidget(
      _buildHome(themeMode: ThemeMode.dark, notificationCount: 4),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, const Color(0xFF0B0720));
    expect(find.byKey(const Key('home-dark-purple-mix')), findsOneWidget);

    expect(find.text('Halo, Alice'), findsOneWidget);
    expect(find.text('DIGI: DISKON GAME'), findsOneWidget);
    expect(find.textContaining('level', findRichText: true), findsNothing);
    expect(find.textContaining('Level', findRichText: true), findsNothing);

    expect(find.byKey(const Key('header-search-button')), findsOneWidget);
    expect(
      find.byKey(const Key('header-notifications-button')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('header-notifications-badge')), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.byKey(const Key('nav-active-pill-Home')), findsOneWidget);
  });

  testWidgets('light mode latar putih bersih #FFFFFF dengan aksen ungu', (
    tester,
  ) async {
    _setScreen(tester);
    await tester.pumpWidget(_buildHome(themeMode: ThemeMode.light));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, const Color(0xFFFFFFFF));
    expect(find.byKey(const Key('home-dark-purple-mix')), findsNothing);

    final searchIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const Key('header-search-button')),
        matching: find.byIcon(Icons.search_rounded),
      ),
    );
    expect(searchIcon.color, AppPalette.light.iconColor);
    expect(find.byKey(const Key('header-notifications-badge')), findsNothing);
    expect(find.byKey(const Key('nav-active-pill-Home')), findsOneWidget);
  });

  testWidgets('aksi header search, notifikasi, dan profil berfungsi nyata', (
    tester,
  ) async {
    _setScreen(tester);
    await tester.pumpWidget(
      _buildHome(themeMode: ThemeMode.dark, notificationCount: 2),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('header-search-button')));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(
      find.byKey(const Key('game-search-field')),
    );
    expect(field.focusNode?.hasFocus, isTrue);

    await tester.tap(find.byKey(const Key('header-notifications-button')));
    await tester.pumpAndSettle();
    expect(find.byType(AlertsPage), findsOneWidget);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('header-profile-button')));
    await tester.pumpAndSettle();
    expect(find.byType(ProfilePage), findsOneWidget);
  });

  testWidgets(
    'tap cepat ikon notifikasi saat pencarian fokus melepas fokus tanpa freeze/duplikat',
    (tester) async {
      _setScreen(tester);
      await tester.pumpWidget(
        _buildHome(
          themeMode: ThemeMode.dark,
          notificationCount: 1,
          notificationsResult: (
            rows: [
              <String, dynamic>{
                'id': 77,
                'title': 'Flash Sale Elden Ring',
                'body': 'Diskon 50% hanya hari ini.',
                'target': 'all',
                'created_at': DateTime.now().toIso8601String(),
                'sender_name': 'Admin DIGI',
              },
            ],
            error: null,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Fokuskan input pencarian seperti ketika user menekan search lalu
      // langsung mengetuk ikon notifikasi beberapa kali.
      await tester.tap(find.byKey(const Key('header-search-button')));
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(
        find.byKey(const Key('game-search-field')),
      );
      expect(field.focusNode?.hasFocus, isTrue);

      final bell = find.byKey(const Key('header-notifications-button'));
      await tester.tap(bell);
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tap(bell, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(field.focusNode?.hasFocus, isFalse);
      expect(find.byType(AlertsPage), findsOneWidget);
      expect(find.text('Flash Sale Elden Ring'), findsOneWidget);

      await tester.tap(find.byKey(const Key('alerts-back-button')));
      await tester.pumpAndSettle();
      expect(find.byType(AlertsPage), findsNothing);
      expect(find.byType(DiscoverPage), findsOneWidget);
    },
  );

  testWidgets(
    'alerts menampilkan pesan sesi berakhir secara aman tanpa throw exception',
    (tester) async {
      _setScreen(tester);
      await tester.pumpWidget(
        _buildHome(themeMode: ThemeMode.light, notificationCount: 1),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('header-notifications-button')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(AlertsPage), findsOneWidget);
      expect(
        find.text('Sesi berakhir. Silakan masuk kembali.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('header dan bottom nav tidak overflow di layar sempit 320dp', (
    tester,
  ) async {
    _setScreen(tester, width: 320, height: 640);
    await tester.pumpWidget(
      _buildHome(
        themeMode: ThemeMode.dark,
        notificationCount: 120,
        nama: 'Nama Pengguna Sangat Panjang Sekali',
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(DiscoverHeader), findsOneWidget);
    expect(find.byType(DiscoverBottomNav), findsOneWidget);
    expect(find.text('99+'), findsOneWidget);
  });
}
