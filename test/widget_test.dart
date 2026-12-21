import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'package:digi/config/app_theme.dart';
import 'package:digi/models/promo_game.dart';
import 'package:digi/pages/discover_page.dart';
import 'package:digi/pages/game_detail_page.dart';
import 'package:digi/providers/auth_provider.dart';
import 'package:digi/providers/promo_game_provider.dart';
import 'package:digi/providers/realtime_promo_provider.dart';
import 'package:digi/providers/theme_mode_provider.dart';
import 'package:digi/providers/wishlist_provider.dart';
import 'package:digi/services/promo_game_service.dart';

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
  @override
  void connect() {}
}

PromoGame _promo({
  required int id,
  required String nama,
  required double hargaAwal,
  required double hargaDiskon,
}) {
  return PromoGame(
    idPromo: id,
    namaGame: nama,
    platform: 'PS5',
    hargaAwal: hargaAwal,
    hargaDiskon: hargaDiskon,
    gambarGame: '$nama.jpg',
    batasPromo: DateTime(2030, 1, 1),
    statusPromo: 'aktif',
    genre: 'RPG',
    deskripsi: 'Deskripsi $nama',
    toko: 'Steam',
  );
}

void main() {
  testWidgets('discover opens game details and returns', (tester) async {
    await initializeDateFormatting('id_ID');

    final fixtures = [
      _promo(
        id: 1,
        nama: 'Hogwarts Legacy',
        hargaAwal: 1000000,
        hargaDiskon: 200000,
      ),
      _promo(
        id: 2,
        nama: 'Cyberpunk 2077',
        hargaAwal: 800000,
        hargaDiskon: 400000,
      ),
      _promo(
        id: 3,
        nama: 'God of War Ragnarök',
        hargaAwal: 900000,
        hargaDiskon: 630000,
      ),
    ];

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<PromoGameProvider>(
            create: (_) =>
                PromoGameProvider(service: _FakePromoGameService(fixtures))
                  ..loadPromos(),
          ),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(
            create: (_) => ThemeModeProvider(initialMode: ThemeMode.light),
          ),
          ChangeNotifierProvider<RealtimePromoProvider>(
            create: (_) => _FakeRealtimePromoProvider(),
          ),
          ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: const DiscoverPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('DIGI: DISKON GAME'), findsOneWidget);
    expect(find.text('Top Deals'), findsOneWidget);
    expect(find.text('Trending Drops'), findsOneWidget);
    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(find.byIcon(Icons.notifications_none), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('game-search-field')),
      'Cyberpunk',
    );
    await tester.pump();

    expect(find.text('Cyberpunk 2077'), findsOneWidget);
    expect(find.text('God of War Ragnarök'), findsNothing);
    expect(find.text('Hogwarts Legacy'), findsNothing);
    await tester.enterText(find.byKey(const Key('game-search-field')), '');
    await tester.pump();

    await tester.tap(find.text('Hogwarts Legacy').first);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();

    expect(find.text('GAME DETAILS'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(GameDetailPage),
        matching: find.text('Hogwarts Legacy'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Back'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();

    expect(find.text('DIGI: DISKON GAME'), findsOneWidget);
  });
}
