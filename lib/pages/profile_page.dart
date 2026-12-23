import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_mode_provider.dart';
import '../widgets/discover_bottom_nav.dart';
import 'admin_panel_page.dart';
import 'explore_page.dart';
import 'login_page.dart';
import 'wishlist_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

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
    final pal = context.palette;
    final auth = context.watch<AuthProvider>();
    final nama = auth.displayName ?? 'Pemain DiGi';
    final email =
        auth.user?.email ??
        auth.emailUser?['email']?.toString() ??
        'Tidak ada email';
    final isAdmin = auth.isAdmin;
    final tema = context.watch<ThemeModeProvider>();
    final inisial = nama.trim().isEmpty
        ? 'D'
        : nama.trim().substring(0, 1).toUpperCase();

    return Scaffold(
      extendBody: true,
      backgroundColor: pal.background,
      appBar: AppBar(
        backgroundColor: pal.background,
        iconTheme: IconThemeData(color: pal.text),
        title: Text('Profile', style: TextStyle(color: pal.text, fontSize: 18)),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            24,
            16,
            24,
            DiscoverBottomNav.contentBottomPadding(context),
          ),
          children: [
            Center(
              child: CircleAvatar(
                radius: 36,
                backgroundColor: pal.accent,
                child: Text(
                  inisial,
                  style: TextStyle(
                    color: pal.onAccent,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              nama,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: pal.text,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              email,
              textAlign: TextAlign.center,
              style: TextStyle(color: pal.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 12),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isAdmin ? pal.accent : pal.surfaceAlt,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: pal.border),
                ),
                child: Text(
                  isAdmin ? 'ADMIN' : 'USER',
                  style: TextStyle(
                    color: isAdmin ? pal.onAccent : pal.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            _appearanceSection(context, tema),
            const SizedBox(height: 20),
            if (isAdmin) ...[
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: pal.accent,
                    foregroundColor: pal.onAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const AdminPanelPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                  label: const Text(
                    'Admin Panel',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: pal.text,
                  side: BorderSide(color: pal.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => _keluar(context),
                icon: const Icon(Icons.logout_outlined, size: 18),
                label: const Text(
                  'Keluar',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DiscoverBottomNav(
        selectedIndex: 3,
        onHome: () => Navigator.pop(context),
        onWishlist: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const WishlistPage()),
          );
        },
        onExplore: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const ExplorePage()),
          );
        },
      ),
    );
  }

  Widget _appearanceSection(BuildContext context, ThemeModeProvider tema) {
    final pal = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Appearance',
          style: TextStyle(
            color: pal.text,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Ikuti tema perangkat atau pilih tampilan secara manual.',
          style: TextStyle(color: pal.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: pal.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: pal.border),
          ),
          child: Column(
            children: [
              _themeOption(
                context,
                mode: ThemeMode.system,
                current: tema.mode,
                icon: Icons.brightness_auto_outlined,
                title: 'System Default',
                subtitle: 'Ikuti tema perangkat',
                onTap: () => tema.setMode(ThemeMode.system),
              ),
              Divider(height: 1, color: pal.border),
              _themeOption(
                context,
                mode: ThemeMode.light,
                current: tema.mode,
                icon: Icons.light_mode_outlined,
                title: 'Light Mode',
                subtitle: 'Tampilan terang',
                onTap: () => tema.setMode(ThemeMode.light),
              ),
              Divider(height: 1, color: pal.border),
              _themeOption(
                context,
                mode: ThemeMode.dark,
                current: tema.mode,
                icon: Icons.dark_mode_outlined,
                title: 'Dark Mode',
                subtitle: 'Tampilan gelap',
                onTap: () => tema.setMode(ThemeMode.dark),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _themeOption(
    BuildContext context, {
    required ThemeMode mode,
    required ThemeMode current,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final pal = context.palette;
    final selected = mode == current;
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(
                icon,
                color: selected ? pal.accent : pal.iconColor,
                size: 22,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: pal.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(color: pal.textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: selected ? pal.accent : pal.textSubtle,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
