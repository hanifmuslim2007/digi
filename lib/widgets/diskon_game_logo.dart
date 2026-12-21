import 'package:flutter/material.dart';

import '../config/brand_colors.dart';

/// Logo Diskon Game: ikon gamepad dengan lencana persen di pojok
/// (gaming + diskon) di sebelah kiri, wordmark di sebelah kanannya.
///
/// Dipakai bersama oleh Splash Screen ([onDark] `false`, di atas
/// background terang) dan header Onboarding Screen ([onDark] `true`,
/// di atas gradasi ungu gelap) supaya identitasnya selalu sama.
class DiskonGameLogo extends StatelessWidget {
  const DiskonGameLogo({
    super.key,
    this.markSize = 64,
    this.fontSize = 30,
    this.onDark = false,
    this.showWordmark = true,
  });

  /// Ukuran kotak ikon logo.
  final double markSize;

  /// Ukuran teks "Diskon Game".
  final double fontSize;

  /// `true` bila logo diletakkan di atas background gelap.
  final bool onDark;

  /// Set `false` untuk hanya menampilkan ikonnya saja.
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final Color textColor = onDark
        ? DiskonGameColors.white
        : DiskonGameColors.deepMidnight;
    final Color accentColor = onDark
        ? DiskonGameColors.lightLavender
        : DiskonGameColors.primaryPurple;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: DiskonGameMark(size: markSize, onDark: onDark),
        ),
        if (showWordmark) ...[
          SizedBox(width: markSize * 0.24),
          Flexible(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Diskon ',
                    style: TextStyle(color: textColor),
                  ),
                  TextSpan(
                    text: 'Game',
                    style: TextStyle(color: accentColor),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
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

/// Ikon logo Diskon Game tanpa wordmark: kotak gradasi ungu berisi
/// gamepad, dengan lencana `%` melingkar di pojok kanan atas.
class DiskonGameMark extends StatelessWidget {
  const DiskonGameMark({super.key, required this.size, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final Color iconColor = onDark
        ? DiskonGameColors.primaryPurple
        : DiskonGameColors.white;
    final Color badgeColor = onDark
        ? DiskonGameColors.primaryPurple
        : DiskonGameColors.white;
    final Color badgeTextColor = onDark
        ? DiskonGameColors.white
        : DiskonGameColors.primaryPurple;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: onDark
              ? [DiskonGameColors.white, DiskonGameColors.paleLavender]
              : [DiskonGameColors.primaryPurple, DiskonGameColors.softPurple],
        ),
        borderRadius: BorderRadius.circular(size * 0.30),
        boxShadow: [
          BoxShadow(
            color: DiskonGameColors.primaryPurple.withValues(alpha: 0.28),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Center(
            child: Icon(
              Icons.sports_esports_rounded,
              size: size * 0.54,
              color: iconColor,
            ),
          ),
          Positioned(
            top: -size * 0.13,
            right: -size * 0.13,
            child: Container(
              width: size * 0.42,
              height: size * 0.42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: DiskonGameColors.lightLavender,
                  width: size * 0.035,
                ),
                boxShadow: [
                  BoxShadow(
                    color: DiskonGameColors.deepMidnight.withValues(
                      alpha: 0.16,
                    ),
                    blurRadius: size * 0.14,
                    offset: Offset(0, size * 0.04),
                  ),
                ],
              ),
              child: Text(
                '%',
                style: TextStyle(
                  color: badgeTextColor,
                  fontSize: size * 0.25,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
