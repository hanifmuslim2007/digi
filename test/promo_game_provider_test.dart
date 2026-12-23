import 'dart:math';

import 'package:digi/models/promo_game.dart';
import 'package:digi/providers/promo_game_provider.dart';
import 'package:digi/services/promo_game_service.dart';
import 'package:flutter_test/flutter_test.dart';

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

PromoGame _game(int id) {
  return PromoGame(
    idPromo: id,
    namaGame: 'Game $id',
    platform: 'PC',
    hargaAwal: 100000,
    hargaDiskon: 50000,
    gambarGame: '',
    batasPromo: DateTime(2026, 12, 31),
    statusPromo: 'aktif',
    genre: 'RPG',
    deskripsi: '',
  );
}

void main() {
  group('urutan katalog PromoGameProvider', () {
    final sample = List<PromoGame>.generate(8, (i) => _game(i + 1));
    final sampleIds = sample.map((game) => game.idPromo).toList();

    test('loadPromos biasa mempertahankan urutan dari server', () async {
      final provider = PromoGameProvider(
        service: _FakePromoGameService(sample),
        random: Random(42),
      );

      await provider.loadPromos();

      expect(provider.promos.map((game) => game.idPromo), sampleIds);
    });

    test('refreshPromos mengacak urutan tanpa mengubah isi data', () async {
      final provider = PromoGameProvider(
        service: _FakePromoGameService(sample),
        random: Random(42),
      );

      await provider.loadPromos();
      await provider.refreshPromos();

      final refreshedIds = provider.promos.map((game) => game.idPromo).toList();
      expect(refreshedIds, isNot(sampleIds));
      expect(
        List<int>.of(refreshedIds)..sort(),
        List<int>.of(sampleIds)..sort(),
      );
      // Daftar yang dilihat pengguna berasal dari urutan yang sama.
      expect(provider.filteredPromos.map((game) => game.idPromo), refreshedIds);
    });

    test('loadPromos setelah refresh kembali ke urutan server', () async {
      final provider = PromoGameProvider(
        service: _FakePromoGameService(sample),
        random: Random(42),
      );

      await provider.refreshPromos();
      await provider.loadPromos();

      expect(provider.promos.map((game) => game.idPromo), sampleIds);
    });
  });
}
