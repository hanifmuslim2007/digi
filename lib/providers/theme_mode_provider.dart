import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mengelola pilihan tema DiGi: system, light, atau dark.
///
/// Default untuk pengguna baru adalah [ThemeMode.system] sehingga aplikasi
/// mengikuti pengaturan perangkat. Pilihan manual disimpan di
/// SharedPreferences; memilih System Default menghapus preferensi manual.
class ThemeModeProvider extends ChangeNotifier {
  ThemeModeProvider({ThemeMode initialMode = ThemeMode.system})
    : _mode = initialMode;

  static const String _key = 'digi_theme_mode';

  ThemeMode _mode;

  ThemeMode get mode => _mode;
  bool get isSystem => _mode == ThemeMode.system;

  Brightness get effectiveBrightness {
    return switch (_mode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system =>
        WidgetsBinding.instance.platformDispatcher.platformBrightness,
    };
  }

  bool get isDark => effectiveBrightness == Brightness.dark;

  static Future<ThemeMode> loadSavedMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return switch (prefs.getString(_key)) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (_) {
      return ThemeMode.system;
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      if (mode == ThemeMode.system) {
        await prefs.remove(_key);
      } else {
        await prefs.setString(_key, mode.name);
      }
    } catch (_) {
      // Perubahan tema di sesi berjalan tetap diterapkan walaupun
      // penyimpanan lokal tidak tersedia.
    }
  }

  /// Toggle cepat berdasarkan tema efektif saat ini. Dipakai hanya untuk
  /// kompatibilitas; jalur utama pengaturan tema ada di Profile.
  Future<void> toggle() => setMode(isDark ? ThemeMode.light : ThemeMode.dark);
}
