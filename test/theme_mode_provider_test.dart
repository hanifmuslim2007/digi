import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:digi/providers/theme_mode_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('default baru adalah system', () async {
    expect(await ThemeModeProvider.loadSavedMode(), ThemeMode.system);
    final provider = ThemeModeProvider();
    expect(provider.mode, ThemeMode.system);
    expect(provider.isSystem, isTrue);
  });

  test('memilih light dan dark tersimpan', () async {
    final provider = ThemeModeProvider();

    await provider.setMode(ThemeMode.light);
    expect(provider.mode, ThemeMode.light);
    expect(await ThemeModeProvider.loadSavedMode(), ThemeMode.light);

    await provider.setMode(ThemeMode.dark);
    expect(provider.mode, ThemeMode.dark);
    expect(await ThemeModeProvider.loadSavedMode(), ThemeMode.dark);
  });

  test('kembali ke system menghapus preferensi manual', () async {
    final provider = ThemeModeProvider(initialMode: ThemeMode.dark);
    await provider.setMode(ThemeMode.system);

    expect(provider.mode, ThemeMode.system);
    expect(await ThemeModeProvider.loadSavedMode(), ThemeMode.system);
  });
}
