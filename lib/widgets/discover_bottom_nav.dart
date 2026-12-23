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
    this.onExplore,
    this.onProfile,
  });

  final int selectedIndex;
  final VoidCallback? onHome;
  final VoidCallback? onWishlist;
  final VoidCallback? onExplore;
  final VoidCallback? onProfile;

  /// Tinggi kapsul navigasi. Hanya ikon yang ditampilkan, sehingga
  /// tingginya dibuat lebih ramping daripada desain berlabel sebelumnya.
  static const double capsuleHeight = 64;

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
    (label: 'Explore', icon: Icons.explore_outlined),
    (label: 'Profile', icon: Icons.person_outline),
  ];

  VoidCallback? _callbackFor(int index) {
    return switch (index) {
      0 => onHome,
      1 => onWishlist,
      2 => onExplore,
      3 => onProfile,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final route = ModalRoute.of(context);
    final transitionListenable = Listenable.merge([
      if (route?.animation != null) route!.animation,
      if (route?.secondaryAnimation != null) route!.secondaryAnimation,
    ]);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final sideMargin = screenWidth >= 600
        ? tabletHorizontalMargin
        : horizontalMargin;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    // Material kaca dari token tema: surface ungu-indigo semi-transparan di dark
    // dan putih bersih semi-transparan di light dengan border tipis.
    final glassColor = pal.surface.withValues(alpha: isDark ? 0.84 : 0.92);
    final borderColor = pal.border.withValues(alpha: isDark ? 0.65 : 0.82);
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
                      color:
                          (isDark
                                  ? const Color(0xFF04020F)
                                  : const Color(0xFF25134D))
                              .withValues(alpha: isDark ? 0.45 : 0.10),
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
                      // Lapisan kaca: hanya permukaan ini yang di-blur dan hanya saat
                      // rute aktif & tidak sedang animasi transisi agar tidak
                      // memicu GPU blur berlapis di dalam SaveLayer transisi.
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: ListenableBuilder(
                            listenable: transitionListenable,
                            builder: (context, _) {
                              final settled =
                                  (route?.isCurrent ?? true) &&
                                  !(route?.animation?.isAnimating ?? false) &&
                                  !(route?.secondaryAnimation?.isAnimating ??
                                      false);
                              if (!settled) {
                                return DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: pal.surface.withValues(
                                      alpha: isDark ? 0.94 : 0.96,
                                    ),
                                    borderRadius: capsuleRadius,
                                    border: Border.all(color: borderColor),
                                  ),
                                );
                              }
                              return BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 10,
                                  sigmaY: 10,
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: glassColor,
                                    borderRadius: capsuleRadius,
                                    border: Border.all(color: borderColor),
                                  ),
                                ),
                              );
                            },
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
                        // Setiap item mendapat lebar yang sama besar
                        // (Expanded), sehingga ikon tersebar simetris.
                        child: Row(
                          children: [
                            for (var index = 0; index < _items.length; index++)
                              Expanded(
                                child: _NavItem(
                                  label: _items[index].label,
                                  icon: _items[index].icon,
                                  active: index == selectedIndex,
                                  onTap: _callbackFor(index),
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
    );
  }
}

/// Satu item navigasi yang hanya menampilkan ikon.
///
/// Label teks hanya dipertahankan sebagai label semantik untuk
/// aksesibilitas (screen reader), tidak digambar pada layar. Item aktif
/// dibedakan lewat warna aksen dan latar tipis bernuansa ungu di belakang ikon.
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final color = active ? pal.accent : pal.textMuted;

    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: InkWell(
        onTap: onTap,
        splashColor: pal.accent.withValues(alpha: 0.14),
        highlightColor: pal.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(
          DiscoverBottomNav.capsuleHeight / 2,
        ),
        // Ikon tepat di tengah selnya secara horizontal dan vertikal.
        // Stack berukuran seragam menjaga bounding box dan titik pusat semua
        // ikon tetap identik sambil menampilkan tint tipis saat aktif.
        child: Center(
          child: SizedBox(
            width: 58,
            height: 42,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedOpacity(
                  opacity: active ? 1.0 : 0.0,
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  child: DecoratedBox(
                    key: active ? Key('nav-active-pill-$label') : null,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF6A2FC8)
                              .withValues(alpha: isDark ? 0.34 : 0.14),
                          const Color(0xFFD874F2)
                              .withValues(alpha: isDark ? 0.24 : 0.11),
                        ],
                      ),
                      border: Border.all(
                        color:
                            (isDark
                                    ? const Color(0xFFD1B8FF)
                                    : const Color(0xFF6A2FC8))
                                .withValues(alpha: isDark ? 0.28 : 0.18),
                      ),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
                SizedBox(
                  width: 28,
                  height: 28,
                  child: TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: color),
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    builder: (context, animatedColor, child) =>
                        Icon(icon, size: 24, color: animatedColor ?? color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
