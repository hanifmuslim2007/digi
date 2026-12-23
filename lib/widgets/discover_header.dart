import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../config/brand_colors.dart';
import '../pages/alerts_page.dart';
import '../pages/explore_page.dart';
import '../pages/profile_page.dart';
import '../providers/auth_provider.dart';
import '../providers/realtime_promo_provider.dart';

class DiscoverHeader extends StatelessWidget {
  const DiscoverHeader({super.key, this.onSearchTap});

  final VoidCallback? onSearchTap;

  void _bukaHalaman(BuildContext context, Widget halaman) {
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => halaman));
  }

  int _bacaJumlahNotifikasi(BuildContext context) {
    try {
      return context.select<RealtimePromoProvider, int>(
        (provider) => provider.notificationCount,
      );
    } on ProviderNotFoundException {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();
    final namaMentah = auth.displayName?.trim() ?? '';
    final namaSapaan = namaMentah.isEmpty ? 'Pemain DiGi' : namaMentah;
    final inisial = namaMentah.isEmpty
        ? null
        : namaMentah.substring(0, 1).toUpperCase();
    final notificationCount = _bacaJumlahNotifikasi(context);
    final iconTint = isDark ? Colors.white : pal.iconColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 8, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: 'Profil pengguna $namaSapaan',
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const Key('header-profile-button'),
                  onTap: () => _bukaHalaman(context, const ProfilePage()),
                  borderRadius: BorderRadius.circular(14),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          _HeaderAvatar(
                            initial: inisial,
                            isDark: isDark,
                            iconColor: pal.iconColor,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Halo, $namaSapaan',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: pal.text,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  'DIGI: DISKON GAME',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: isDark
                                        ? DiskonGameColors.lightLavender
                                        : pal.accent,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            key: const Key('header-search-button'),
            onPressed: () {
              if (onSearchTap != null) {
                onSearchTap!();
                return;
              }
              _bukaHalaman(context, const ExplorePage());
            },
            tooltip: 'Cari game',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: Icon(Icons.search_rounded, color: iconTint, size: 24),
          ),
          IconButton(
            key: const Key('header-notifications-button'),
            onPressed: () => _bukaHalaman(context, const AlertsPage()),
            tooltip: 'Notifikasi promo',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  Icons.notifications_none_rounded,
                  color: iconTint,
                  size: 24,
                ),
                if (notificationCount > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      key: const Key('header-notifications-badge'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            DiskonGameColors.primaryPurple,
                            Color(0xFFD874F2),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: pal.background, width: 1.5),
                      ),
                      child: Center(
                        child: Text(
                          notificationCount > 99 ? '99+' : '$notificationCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderAvatar extends StatelessWidget {
  const _HeaderAvatar({
    required this.initial,
    required this.isDark,
    required this.iconColor,
  });

  final String? initial;
  final bool isDark;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [DiskonGameColors.primaryPurple, Color(0xFFD874F2)],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? DiskonGameColors.darkPurple : const Color(0xFFF3EEFF),
        ),
        child: Center(
          child: initial != null
              ? Text(
                  initial!,
                  style: TextStyle(
                    color: isDark ? Colors.white : iconColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                )
              : Icon(
                  Icons.person_rounded,
                  size: 19,
                  color: isDark ? Colors.white : iconColor,
                ),
        ),
      ),
    );
  }
}
