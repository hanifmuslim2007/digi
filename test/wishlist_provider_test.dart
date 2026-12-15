import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:digi/models/promo_game.dart';
import 'package:digi/providers/wishlist_provider.dart';

PromoGame _promo({double hargaDiskon = 50000}) {
  return PromoGame(
    idPromo: 7,
    namaGame: 'Game Uji',
    platform: 'Steam',
    hargaAwal: 100000,
    hargaDiskon: hargaDiskon,
    gambarGame: 'https://example.com/game.jpg',
    batasPromo: DateTime(2027, 1, 1),
    statusPromo: 'aktif',
    genre: 'RPG',
    deskripsi: '',
    toko: 'Steam',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('toggle menyimpan entry dan baseline harga', () async {
    final provider = WishlistProvider();
    await provider.bindToOwner('backend:1');

    expect(provider.toggle(_promo()), isTrue);
    expect(provider.isWishlisted(7), isTrue);
    expect(provider.entryFor(7)!.priceWhenAdded, 50000);
  });

  test(
    'data dimuat ulang untuk pemilik yang sama dan kosong untuk akun lain',
    () async {
      final first = WishlistProvider();
      await first.bindToOwner('backend:1');
      first.toggle(_promo());

      final second = WishlistProvider();
      await second.bindToOwner('backend:1');
      expect(second.isWishlisted(7), isTrue);

      await second.bindToOwner('backend:2');
      expect(second.entries, isEmpty);
    },
  );

  test('remove dan restore mempertahankan baseline', () async {
    final provider = WishlistProvider();
    await provider.bindToOwner('backend:1');
    provider.toggle(_promo());

    final entry = provider.entryFor(7)!;
    expect(provider.remove(7), isTrue);
    expect(provider.isWishlisted(7), isFalse);

    provider.restore(entry);
    expect(provider.isWishlisted(7), isTrue);
    expect(provider.entryFor(7)!.priceWhenAdded, 50000);
  });
}
