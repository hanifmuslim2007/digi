import 'dart:ui';

import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// Navigasi bawah mengambang berbentuk kapsul dengan material frosted glass.
///
/// Warna kapsul berasal dari [AppPalette] tema aktif (surface, border, accent),
/// sehingga identitas dark charcoal dan lime green DIGI tetap dipertahankan
/// pada Light Mode maupun Dark Mode. Hanya bentuk, posisi, transparansi,
/// blur, border, dan komposisi yang mengikuti referensi glassmorphism.
class DiscoverBottomNav extends StatelessWidget {
  const DiscoverBottomNav({
    super.key,
    this.selectedIndex = 0,
    this.onHome,
    this.onWishlist,
    this.onAlerts,
    this.onProfile,
  });

  final int selectedIndex;
  final VoidCallback? onHome;
  final VoidCallback? onWishlist;
  final VoidCallback? onAlerts;
  final VoidCallback? onProfile;

  /// Tinggi kapsul navigasi.
  static const double capsuleHeight = 76;

  /// Jarak antara tepi bawah kapsul dan batas atas safe area bawah.
  static const double floatingBottomGap = 14;

  /// Jarak kapsul dari tepi kiri dan kanan layar pada smartphone.
  static const double horizontalMargin = 16;

  /// Jarak kapsul dari tepi layar pada tablet (>= 600dp).
  static const double tabletHorizontalMargin = 24;

  /// Lebar maksimum kapsul agar tetap proporsional pada tablet.
  static const double maxCapsuleWidth = 560;

  /// Ruang kosong di bawah konten scroll agar item terakhir tidak tertutup
  /// kapsul. Nilai ini mencakup inset safe area bawah, jarak mengambang,
  /// tinggi kapsul, dan ruang napas di bawah kapsul.
  ///
  /// Halaman yang memakai navbar ini sebaiknya memakai `extendBody: true`
  /// pada [Scaffold] dan padding bawah scroll view dari fungsi ini.
  static double contentBottomPadding(BuildContext context) {
    return MediaQuery.paddingOf(context).bottom +
        floatingBottomGap +
        capsuleHeight +
        20;
  }

  static const _items = [
    (label: 'Home', icon: Icons.home_outlined),
    (label: 'Wishlist', icon: Icons.favorite_border),
    (label: 'Notifikasi', icon: Icons.notifications_none),
    (label: 'Profile', icon: Icons.person_outline),
  ];

  VoidCallback? _callbackFor(int index) {
    return switch (index) {
      0 => onHome,
      1 => onWishlist,
      2 => onAlerts,
      3 => onProfile,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final sideMargin = screenWidth >= 600
        ? tabletHorizontalMargin
        : horizontalMargin;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    // Material kaca dari token tema: surface semi-transparan dan border tipis.
    final glassColor = pal.surface.withValues(alpha: isDark ? 0.74 : 0.80);
    final borderColor = pal.border.withValues(alpha: isDark ? 0.55 : 0.70);
    final capsuleRadius = BorderRadius.circular(capsuleHeight / 2);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        sideMargin,
        8,
        sideMargin,
        bottomInset + floatingBottomGap,
      ),
      child: SizedBox(
        height: capsuleHeight,
        child: Align(
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxCapsuleWidth),
            child: SizedBox(
              width: double.infinity,
              height: capsuleHeight,
              // Shadow berada di luar clip agar tidak terpotong bentuk kapsul.
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: capsuleRadius,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.38 : 0.12,
                      ),
                      blurRadius: isDark ? 26 : 20,
                      offset: const Offset(0, 10),
                      spreadRadius: -6,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: capsuleRadius,
                  child: Stack(
                    children: [
                      // Lapisan kaca: hanya permukaan ini yang di-blur.
                      // Ikon dan label sengaja berada di luar filter agar
                      // selalu tajam di atas material frosted glass.
                      Positioned.fill(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                          child: Container(
                            decoration: BoxDecoration(
                              color: glassColor,
                              borderRadius: capsuleRadius,
                              border: Border.all(color: borderColor),
                            ),
                          ),
                        ),
                      ),
                      // Highlight permukaan yang sangat lembut: cukup
                      // terlihat sebagai kaca, bukan plastik mengilap.
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.white.withValues(
                                    alpha: isDark ? 0.06 : 0.28,
                                  ),
                                  Colors.white.withValues(alpha: 0),
                                ],
                                stops: const [0, 0.5],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Material(
                        type: MaterialType.transparency,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final itemWidth =
                                constraints.maxWidth / _items.length;
                            // Ukuran label sama untuk semua item pada
                            // perangkat yang sama, lalu mengecil merata
                            // pada layar sempit agar tidak terpotong.
                            final labelFontSize = itemWidth >= 80
                                ? 12.0
                                : itemWidth >= 70
                                ? 11.0
                                : 10.0;
                            return Row(
                              children: [
                                for (
                                  var index = 0;
                                  index < _items.length;
                                  index++
                                )
                                  Expanded(
                                    child: _NavItem(
                                      label: _items[index].label,
                                      icon: _items[index].icon,
                                      active: index == selectedIndex,
                                      labelFontSize: labelFontSize,
                                      onTap: _callbackFor(index),
                                    ),
                                  ),
                              ],
                            );
                          },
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
    );
  }
}

/// Satu item navigasi dengan struktur tetap untuk semua menu.
///
/// Slot ikon, label, dan indikator memiliki tinggi tetap agar pergantian
/// tab hanya mengubah warna dan indikator aktif, tanpa layout shift.
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.labelFontSize,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final double labelFontSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final color = active ? pal.accent : pal.textMuted;

    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: InkWell(
        onTap: onTap,
        splashColor: pal.accent.withValues(alpha: 0.14),
        highlightColor: pal.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Container ikon seragam: bounding box semua ikon sama meski
            // glyph aslinya memiliki ruang kosong internal yang berbeda.
            SizedBox(
              width: 28,
              height: 28,
              child: Center(
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: color),
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  builder: (context, animatedColor, child) =>
                      Icon(icon, size: 24, color: animatedColor ?? color),
                ),
              ),
            ),
            const SizedBox(height: 3),
            SizedBox(
              height: 16,
              child: Center(
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: color),
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  builder: (context, animatedColor, child) => Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: animatedColor ?? color,
                      fontSize: labelFontSize,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 5),
            // Slot indikator selalu disediakan, aktif atau tidak, sehingga
            // kemunculan garis aktif tidak menggeser ikon dan label.
            SizedBox(
              height: 4,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  width: 18,
                  height: 3,
                  decoration: BoxDecoration(
                    color: active ? pal.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
