import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../pages/login_page.dart';
import '../pages/profile_page.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_mode_provider.dart';

class DiscoverHeader extends StatelessWidget {
  const DiscoverHeader({super.key});

  Future<void> _keluar(BuildContext context) async {
    await context.read<AuthProvider>().signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _bukaPengaturanTema(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const ProfilePage()),
    );
  }

  IconData _ikonTema(ThemeModeProvider tema) {
    return switch (tema.mode) {
      ThemeMode.light => Icons.light_mode_outlined,
      ThemeMode.dark => Icons.dark_mode_outlined,
      ThemeMode.system => Icons.brightness_auto_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final tema = context.watch<ThemeModeProvider>();
    final auth = context.watch<AuthProvider>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'DIGI: DISKON GAME',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: pal.text,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                ),
                if (auth.displayName != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Halo, ${auth.displayName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: pal.textMuted, fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: () => _bukaPengaturanTema(context),
            tooltip: 'Pengaturan tema',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            icon: Icon(_ikonTema(tema), color: pal.iconColor, size: 21),
          ),
          IconButton(
            onPressed: () => _keluar(context),
            tooltip: 'Keluar',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            icon: Icon(Icons.logout_outlined, color: pal.textMuted, size: 20),
          ),
        ],
      ),
    );
  }
}
