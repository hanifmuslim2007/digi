import 'package:intl/intl.dart';

final NumberFormat _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);
final DateFormat _tanggalDb = DateFormat('yyyy-MM-dd');
final DateFormat _tanggalTampil = DateFormat('d MMM y', 'id_ID');

class PromoGame {
  const PromoGame({
    required this.idPromo,
    required this.namaGame,
    required this.platform,
    required this.hargaAwal,
    required this.hargaDiskon,
    required this.gambarGame,
    required this.batasPromo,
    required this.statusPromo,
    required this.genre,
    required this.deskripsi,
    this.sumber = 'manual',
    this.toko = '',
    this.metacriticScore,
    this.steamRatingPercent,
  });

  final int idPromo;
  final String namaGame;
  final String platform;
  final double hargaAwal;
  final double hargaDiskon;
  final String gambarGame;
  final DateTime batasPromo;
  final String statusPromo;
  final String genre;
  final String deskripsi;
  final String sumber;
  final String toko;

  /// Skor Metacritic (0 sampai 100) dari CheapShark, bila tersedia.
  final int? metacriticScore;

  /// Persentase rating Steam (0 sampai 100) dari CheapShark, bila tersedia.
  final int? steamRatingPercent;

  factory PromoGame.fromJson(Map<String, dynamic> json) {
    return PromoGame(
      idPromo: int.tryParse(json['id_promo']?.toString() ?? '') ?? 0,
      namaGame: json['nama_game']?.toString() ?? '',
      platform: json['platform']?.toString() ?? '',
      hargaAwal: double.tryParse(json['harga_awal']?.toString() ?? '') ?? 0,
      hargaDiskon: double.tryParse(json['harga_diskon']?.toString() ?? '') ?? 0,
      gambarGame: json['gambar_game']?.toString() ?? '',
      batasPromo:
          DateTime.tryParse(json['batas_promo']?.toString() ?? '') ??
          DateTime.now(),
      statusPromo: json['status_promo']?.toString() ?? 'aktif',
      genre: json['genre']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',
      sumber: json['sumber']?.toString() ?? 'manual',
      toko: json['toko']?.toString() ?? '',
      metacriticScore: _parseSkor(json['metacritic_score']),
      steamRatingPercent: _parseSkor(json['steam_rating_percent']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_promo': idPromo,
      'nama_game': namaGame,
      'platform': platform,
      'harga_awal': hargaAwal,
      'harga_diskon': hargaDiskon,
      'gambar_game': gambarGame,
      'batas_promo': _tanggalDb.format(batasPromo),
      'status_promo': statusPromo,
      'genre': genre,
      'deskripsi': deskripsi,
      'sumber': sumber,
      'toko': toko,
      'metacritic_score': metacriticScore,
      'steam_rating_percent': steamRatingPercent,
    };
  }

  static int? _parseSkor(Object? value) {
    final skor = int.tryParse(value?.toString() ?? '');
    if (skor == null || skor <= 0 || skor > 100) return null;
    return skor;
  }

  static String formatRupiah(double nilai) => _rupiah.format(nilai);

  /// Rating utama untuk filter dan tampilan: Metacritic bila ada,
  /// selain itu persentase rating Steam.
  int? get ratingEfektif => metacriticScore ?? steamRatingPercent;

  String get labelRating {
    final rating = ratingEfektif;
    return rating == null ? '' : '★ $rating';
  }

  int get diskonPersen => hargaAwal <= 0
      ? 0
      : (((hargaAwal - hargaDiskon) / hargaAwal) * 100).round();

  String get labelDiskon => '−$diskonPersen%';

  String get formatHargaAwal => _rupiah.format(hargaAwal);
  String get formatHargaDiskon => _rupiah.format(hargaDiskon);
  String get formatBatasPromo => _tanggalTampil.format(batasPromo);

  String get storeUrl {
    final kata = Uri.encodeQueryComponent(namaGame);
    final nama = toko.isEmpty ? platform.toLowerCase() : toko.toLowerCase();
    if (nama.contains('gog')) {
      return 'https://www.gog.com/en/search?q=$kata';
    }
    if (nama.contains('epic')) {
      return 'https://store.epicgames.com/en-US/browse?q=$kata';
    }
    if (nama.contains('playstation') || nama.contains('ps5')) {
      return 'https://store.playstation.com/en-us/search/$kata';
    }
    if (nama.contains('xbox')) {
      return 'https://www.xbox.com/en-US/search?q=$kata';
    }
    if (nama.contains('nintendo')) {
      return 'https://www.nintendo.com/us/search/#q=$kata';
    }
    return 'https://store.steampowered.com/search/?term=$kata';
  }

  /// Satu promo bisa berlaku di beberapa platform sekaligus.
  List<String> get daftarPlatform => platform
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();

  List<String> get daftarToko => toko
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();

  /// Versi pendek untuk kartu: platform pertama + jumlah sisanya.
  String get platformRingkas {
    final daftar = daftarPlatform;
    if (daftar.isEmpty) return platform;
    if (daftar.length == 1) return daftar.first;
    return '${daftar.first} +${daftar.length - 1}';
  }

  bool get dariCheapShark => sumber == 'cheapshark';

  bool get isAktif => statusPromo == 'aktif';

  bool get isKedaluwarsa {
    final now = DateTime.now();
    final hariIni = DateTime(now.year, now.month, now.day);
    final batas = DateTime(batasPromo.year, batasPromo.month, batasPromo.day);
    return batas.isBefore(hariIni);
  }
}
