import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../pages/login_page.dart';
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

  @override
  Widget build(BuildContext context) {
    final tema = context.watch<ThemeModeProvider>();
    final auth = context.watch<AuthProvider>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 360;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'DIGI: DISKON GAME',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.palette.text,
                        fontSize: compact ? 24 : 29,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.5,
                      ),
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 8),
                    Text(
                      'PLAY MORE. PAY LESS.',
                      style: TextStyle(
                        color: context.palette.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                  IconButton(
                    onPressed: tema.toggle,
                    tooltip: tema.isDark
                        ? 'Aktifkan tema putih'
                        : 'Aktifkan tema gelap',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(
                      tema.isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      color: context.palette.accent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () => _keluar(context),
                    tooltip: 'Keluar',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(
                      Icons.logout_outlined,
                      color: context.palette.textMuted,
                      size: 20,
                    ),
                  ),
                ],
              ),
              if (auth.displayName != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Halo, ${auth.displayName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.palette.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
