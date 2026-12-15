import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/promo_game.dart';

/// Satu game yang disimpan di wishlist lokal perangkat.
///
/// Snapshot promo dan harga saat ditambahkan disimpan agar daftar tetap
/// dapat ditampilkan ketika katalog sedang gagal dimuat, serta baseline
/// penurunan harga sejak game disimpan dapat dihitung dari data nyata.
class WishlistEntry {
  const WishlistEntry({
    required this.promo,
    required this.priceWhenAdded,
    required this.addedAt,
  });

  final PromoGame promo;
  final double priceWhenAdded;
  final DateTime addedAt;

  int get idPromo => promo.idPromo;

  Map<String, dynamic> toJson() {
    return {
      'promo': promo.toJson(),
      'price_when_added': priceWhenAdded,
      'added_at': addedAt.toIso8601String(),
    };
  }

  factory WishlistEntry.fromJson(Map<String, dynamic> json) {
    return WishlistEntry(
      promo: PromoGame.fromJson(
        Map<String, dynamic>.from(json['promo'] as Map),
      ),
      priceWhenAdded:
          double.tryParse(json['price_when_added']?.toString() ?? '') ?? 0,
      addedAt:
          DateTime.tryParse(json['added_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

/// Wishlist lokal per akun pada perangkat ini.
///
/// Backend wishlist bersama belum tersedia, jadi data tidak disinkronkan
/// antarperangkat. Pemisahan berdasarkan akun login mencegah wishlist satu
/// pengguna pada perangkat yang sama tertukar dengan pengguna lainnya.
class WishlistProvider extends ChangeNotifier {
  static const String _keyPrefix = 'digi_wishlist_';

  final Map<int, WishlistEntry> _entries = <int, WishlistEntry>{};
  String? _loadedOwnerKey;
  bool _loaded = false;

  bool get isLoaded => _loaded;

  List<WishlistEntry> get entries {
    final values = _entries.values.toList()
      ..sort((a, b) => b.addedAt.compareTo(a.addedAt));
    return List.unmodifiable(values);
  }

  Set<int> get ids => Set.unmodifiable(_entries.keys);

  bool isWishlisted(int idPromo) => _entries.containsKey(idPromo);

  WishlistEntry? entryFor(int idPromo) => _entries[idPromo];

  Future<void> bindToOwner(String? ownerKey) async {
    final nextOwner = (ownerKey == null || ownerKey.isEmpty)
        ? 'guest'
        : ownerKey;
    if (_loadedOwnerKey == nextOwner) return;

    _loadedOwnerKey = nextOwner;
    _entries.clear();

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey(nextOwner));
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map) {
              final entry = WishlistEntry.fromJson(
                Map<String, dynamic>.from(item),
              );
              _entries[entry.idPromo] = entry;
            }
          }
        }
      }
    } catch (_) {
      _entries.clear();
    }

    _loaded = true;
    notifyListeners();
  }

  /// Mengembalikan true bila game kini tersimpan di wishlist.
  bool toggle(PromoGame promo) {
    if (_entries.containsKey(promo.idPromo)) {
      _entries.remove(promo.idPromo);
      notifyListeners();
      _persist();
      return false;
    }

    _entries[promo.idPromo] = WishlistEntry(
      promo: promo,
      priceWhenAdded: promo.hargaDiskon,
      addedAt: DateTime.now(),
    );
    notifyListeners();
    _persist();
    return true;
  }

  bool remove(int idPromo) {
    final removed = _entries.remove(idPromo) != null;
    if (removed) {
      notifyListeners();
      _persist();
    }
    return removed;
  }

  void restore(WishlistEntry entry) {
    _entries[entry.idPromo] = entry;
    notifyListeners();
    _persist();
  }

  String _storageKey(String ownerKey) {
    return '$_keyPrefix${Uri.encodeComponent(ownerKey)}';
  }

  Future<void> _persist() async {
    final owner = _loadedOwnerKey;
    if (owner == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey(owner),
        jsonEncode(_entries.values.map((e) => e.toJson()).toList()),
      );
    } catch (_) {
      // Persistensi bersifat best-effort; state di memori tetap dipakai
      // untuk sesi aplikasi yang sedang berjalan.
    }
  }
}
