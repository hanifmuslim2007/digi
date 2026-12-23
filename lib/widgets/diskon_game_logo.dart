import 'package:flutter/material.dart';

import '../config/brand_colors.dart';

/// Logo Digi: simbol huruf D dengan persen terintegrasi di tengahnya,
/// di sebelah kiri, wordmark "Digi" di sebelah kanannya.
///
/// Dipakai bersama oleh Splash Screen dan header Onboarding Screen supaya
/// identitasnya selalu sama. Asetnya adalah export logo terbaru dari
/// desain (assets/brand), bukan gambar yang digambar ulang di kode.
class DiskonGameLogo extends StatelessWidget {
  const DiskonGameLogo({
    super.key,
    this.markSize = 64,
    this.fontSize = 30,
    this.onDark = false,
    this.showWordmark = true,
    this.wordmarkColor,
    this.markColor,
    this.darkMarkBorderColor,
    this.elevateDarkMark = false,
  });

  /// Ukuran kotak ikon logo.
  final double markSize;

  /// Ukuran teks "Digi".
  final double fontSize;

  /// `true` bila logo diletakkan di atas background gelap.
  final bool onDark;

  /// Set `false` untuk hanya menampilkan ikonnya saja.
  final bool showWordmark;

  /// Override warna wordmark saat diletakkan di atas ungu medium/gelap.
  final Color? wordmarkColor;

  /// Override warna tint mark transparan saat `onDark` `false`.
  final Color? markColor;

  /// Rim opsional untuk menjaga kontras batas ubin ikon saat `onDark` aktif.
  final Color? darkMarkBorderColor;

  /// Elevation lembut untuk memisahkan ubin ikon dari background gradasi.
  final bool elevateDarkMark;

  @override
  Widget build(BuildContext context) {
    final Color textColor =
        wordmarkColor ??
        (onDark
            ? DiskonGameColors.paleLavender
            : DiskonGameColors.deepMidnight);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: DiskonGameMark(
            size: markSize,
            onDark: onDark,
            markColor: markColor,
            darkBorderColor: darkMarkBorderColor,
            elevateDark: elevateDarkMark,
          ),
        ),
        if (showWordmark) ...[
          SizedBox(width: markSize * 0.24),
          Flexible(
            child: Text(
              'Digi',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontSize: fontSize,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.6,
                height: 1.0,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Simbol logo Digi tanpa wordmark.
///
/// Di atas background gelap ([onDark] `true`) tampil sebagai ubin app
/// icon agar tetap terbaca di atas gradasi ungu. Di atas background
/// terang tampil sebagai mark transparan apa adanya.
class DiskonGameMark extends StatelessWidget {
  const DiskonGameMark({
    super.key,
    required this.size,
    this.onDark = false,
    this.markColor,
    this.darkBorderColor,
    this.elevateDark = false,
  });

  final double size;
  final bool onDark;
  final Color? markColor;
  final Color? darkBorderColor;
  final bool elevateDark;

  @override
  Widget build(BuildContext context) {
    if (onDark) {
      final radius = BorderRadius.circular(size * 0.25);
      final needsRim = darkBorderColor != null || elevateDark;
      final tile = ClipRRect(
        borderRadius: radius,
        child: Transform.scale(
          // Sedikit zoom saat ada rim agar tepi ungu bawaan PNG tidak
          // membentuk bingkai ganda atau celah sudut terhadap border luar.
          scale: needsRim ? 1.045 : 1.0,
          child: Image.asset(
            'assets/brand/digi_app_icon_1024.png',
            width: size,
            height: size,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
        ),
      );
      if (!needsRim) {
        return tile;
      }
      return Container(
        decoration: BoxDecoration(
          color: DiskonGameColors.deepMidnight,
          borderRadius: radius,
          border: darkBorderColor != null
              ? Border.all(
                  color: darkBorderColor!,
                  width: 1.4,
                  strokeAlign: BorderSide.strokeAlignOutside,
                )
              : null,
          boxShadow: elevateDark
              ? [
                  BoxShadow(
                    color: DiskonGameColors.deepMidnight.withValues(
                      alpha: 0.30,
                    ),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: tile,
      );
    }
    return Image.asset(
      'assets/brand/digi_mark_320.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      color: markColor,
      colorBlendMode: markColor != null ? BlendMode.srcIn : null,
      excludeFromSemantics: true,
    );
  }
}
