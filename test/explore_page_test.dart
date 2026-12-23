import 'package:digi/config/app_theme.dart';
import 'package:digi/models/promo_game.dart';
import 'package:digi/pages/explore_page.dart';
import 'package:digi/providers/promo_game_provider.dart';
import 'package:digi/providers/realtime_promo_provider.dart';
import 'package:digi/services/promo_game_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _FakePromoGameService extends PromoGameService {
  _FakePromoGameService(this._sample);

  final List<PromoGame> _sample;

  @override
  Future<List<PromoGame>> fetchPromos({
    String query = '',
    String platform = '',
  }) async {
    return List<PromoGame>.of(_sample);
  }
}

PromoGame _game(
  int id,
  String nama, {
  required double hargaAwal,
  required double hargaDiskon,
  int? metacritic,
  int? steam,
}) {
  return PromoGame(
    idPromo: id,
    namaGame: nama,
    platform: 'PC',
    toko: 'Steam',
    hargaAwal: hargaAwal,
    hargaDiskon: hargaDiskon,
    gambarGame: 'https://example.com/game-$id.jpg',
    batasPromo: DateTime(2026, 12, 31),
    statusPromo: 'aktif',
    genre: 'RPG',
    deskripsi: '',
    metacriticScore: metacritic,
    steamRatingPercent: steam,
  );
}

void main() {
  testWidgets('cari, urutkan, dan filter harga/rating pada Explore', (
    tester,
  ) async {
    // Area pandang tinggi agar keempat hasil render berada di viewport.
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(800, 1600);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final provider = PromoGameProvider(
      service: _FakePromoGameService([
        _game(
          1,
          'Game Alpha',
          hargaAwal: 100000,
          hargaDiskon: 50000,
          metacritic: 85,
          steam: 90,
        ),
        _game(
          2,
          'Game Beta',
          hargaAwal: 200000,
          hargaDiskon: 60000,
          metacritic: 60,
          steam: 70,
        ),
        _game(
          3,
          'Game Gamma',
          hargaAwal: 80000,
          hargaDiskon: 72000,
          metacritic: 95,
          steam: 98,
        ),
        _game(4, 'Game Delta', hargaAwal: 150000, hargaDiskon: 120000),
      ]),
    );
    await provider.loadPromos();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<PromoGameProvider>.value(value: provider),
          ChangeNotifierProvider(create: (_) => RealtimePromoProvider()),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const ExplorePage()),
      ),
    );
    await tester.pump();

    double posisiY(String nama) => tester.getTopLeft(find.text(nama)).dy;

    // Default: diskon terbesar (Beta 70%, Alpha 50%, Delta 20%, Gamma 10%).
    expect(posisiY('Game Beta'), lessThan(posisiY('Game Alpha')));
    expect(posisiY('Game Alpha'), lessThan(posisiY('Game Delta')));
    expect(posisiY('Game Delta'), lessThan(posisiY('Game Gamma')));

    // Urut termurah: Alpha 50rb, Beta 60rb, Gamma 72rb, Delta 120rb.
    await tester.tap(find.text('Termurah'));
    await tester.pump();
    expect(posisiY('Game Alpha'), lessThan(posisiY('Game Beta')));
    expect(posisiY('Game Beta'), lessThan(posisiY('Game Gamma')));
    expect(posisiY('Game Gamma'), lessThan(posisiY('Game Delta')));

    // Filter harga maksimal 50rb menyisakan Alpha saja (Beta 60rb gugur).
    await tester.tap(find.text('≤ ${PromoGame.formatRupiah(50000)}'));
    await tester.pump();
    expect(find.text('Game Alpha'), findsOneWidget);
    expect(find.text('Game Beta'), findsNothing);
    expect(find.text('Game Gamma'), findsNothing);
    expect(find.text('Game Delta'), findsNothing);

    // Rating minimal 75 tetap menyisakan Alpha (85).
    await tester.tap(find.text('★ 75+'));
    await tester.pump();
    expect(find.text('Game Alpha'), findsOneWidget);
    expect(find.text('Game Beta'), findsNothing);

    // Pencarian judul yang tidak cocok menampilkan reset filter.
    await tester.enterText(find.byKey(const Key('game-search-field')), 'zzz');
    await tester.pump();
    expect(find.text('Atur ulang filter'), findsOneWidget);

    await tester.tap(find.text('Atur ulang filter'));
    await tester.pump();
    expect(find.text('Game Alpha'), findsOneWidget);
    expect(find.text('Game Beta'), findsOneWidget);
    expect(find.text('Game Gamma'), findsOneWidget);
    expect(find.text('Game Delta'), findsOneWidget);
    final field = tester.widget<TextField>(
      find.byKey(const Key('game-search-field')),
    );
    expect(field.controller?.text, isEmpty);
  });
}
