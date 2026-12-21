import 'package:flutter/material.dart';

import '../config/brand_colors.dart';

/// Ilustrasi utama Onboarding Screen, disusun dari widget Flutter
/// (bukan gambar) agar tajam di semua kepadatan layar dan mudah
/// disesuaikan dengan palet brand.
///
/// Komposisinya satu kartu game gradasi ungu sebagai objek utama —
/// berisi ikon gamepad dan informasi diskon — dengan satu kartu
/// miring di belakangnya, satu pill "price drop" yang melayang,
/// satu sparkle, dan bayangan tanah yang lembut. Jumlah elemen
/// sengaja sedikit agar tampilannya tetap bersih dan premium.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 320;
        final double maxHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 240;
        // Skala dari ukuran kanvas referensi 320 x 230.
        final double s =
            (maxWidth / 320 < maxHeight / 230
                    ? maxWidth / 320
                    : maxHeight / 230)
                .clamp(0.62, 1.15);

        return Center(
          child: SizedBox(
            width: 320 * s,
            height: 230 * s,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // Glow lembut di belakang kartu utama.
                Container(
                  width: 252 * s,
                  height: 252 * s,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        DiskonGameColors.softPurple.withValues(alpha: 0.5),
                        DiskonGameColors.softPurple.withValues(alpha: 0.0),
                      ],
                      stops: const [0.25, 1.0],
                    ),
                  ),
                ),
                // Bayangan tanah: elips tipis dan terang, lebih lebar
                // dari kartu agar terlihat di kedua sisi bawahnya.
                Positioned(
                  bottom: 4 * s,
                  child: Container(
                    width: 232 * s,
                    height: 18 * s,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: DiskonGameColors.deepMidnight.withValues(
                        alpha: 0.13,
                      ),
                    ),
                  ),
                ),
                // Kartu miring di belakang (tumpukan koleksi game).
                Positioned(
                  top: 22 * s,
                  child: Transform.rotate(
                    angle: -0.11,
                    child: Container(
                      width: 238 * s,
                      height: 150 * s,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            DiskonGameColors.paleLavender,
                            DiskonGameColors.lightLavender,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(26 * s),
                        boxShadow: [
                          BoxShadow(
                            color: DiskonGameColors.deepMidnight.withValues(
                              alpha: 0.22,
                            ),
                            blurRadius: 24 * s,
                            offset: Offset(0, 12 * s),
                          ),
                        ],
                      ),
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: 18 * s,
                            bottom: 4 * s,
                          ),
                          child: Text(
                            '%',
                            style: TextStyle(
                              color: DiskonGameColors.primaryPurple.withValues(
                                alpha: 0.20,
                              ),
                              fontSize: 76 * s,
                              fontWeight: FontWeight.w900,
                              height: 1.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Kartu utama.
                Container(
                  width: 252 * s,
                  height: 156 * s,
                  margin: EdgeInsets.only(top: 26 * s),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        DiskonGameColors.primaryPurple,
                        DiskonGameColors.softPurple,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(26 * s),
                    boxShadow: [
                      BoxShadow(
                        color: DiskonGameColors.deepMidnight.withValues(
                          alpha: 0.22,
                        ),
                        blurRadius: 24 * s,
                        offset: Offset(0, 12 * s),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(20 * s),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 11 * s,
                            vertical: 6 * s,
                          ),
                          decoration: BoxDecoration(
                            color: DiskonGameColors.white.withValues(
                              alpha: 0.18,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'GAME DEALS',
                            style: TextStyle(
                              color: DiskonGameColors.white,
                              fontSize: 10 * s,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.6,
                              height: 1.0,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Container(
                              width: 50 * s,
                              height: 50 * s,
                              decoration: BoxDecoration(
                                color: DiskonGameColors.white.withValues(
                                  alpha: 0.16,
                                ),
                                borderRadius: BorderRadius.circular(15 * s),
                              ),
                              child: Icon(
                                Icons.sports_esports_rounded,
                                size: 28 * s,
                                color: DiskonGameColors.white,
                              ),
                            ),
                            SizedBox(width: 14 * s),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Up to -70%',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: DiskonGameColors.white,
                                      fontSize: 21 * s,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.4,
                                      height: 1.1,
                                    ),
                                  ),
                                  SizedBox(height: 3 * s),
                                  Text(
                                    'on selected games',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: DiskonGameColors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                      fontSize: 12.5 * s,
                                      fontWeight: FontWeight.w500,
                                      height: 1.1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // Pill price drop yang melayang di pojok kanan atas.
                Positioned(
                  top: 6 * s,
                  right: 10 * s,
                  child: Transform.rotate(
                    angle: 0.14,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14 * s,
                        vertical: 9 * s,
                      ),
                      decoration: BoxDecoration(
                        color: DiskonGameColors.white,
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: [
                          BoxShadow(
                            color: DiskonGameColors.deepMidnight.withValues(
                              alpha: 0.20,
                            ),
                            blurRadius: 16 * s,
                            offset: Offset(0, 7 * s),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.trending_down_rounded,
                            size: 16 * s,
                            color: DiskonGameColors.primaryPurple,
                          ),
                          SizedBox(width: 6 * s),
                          Text(
                            'Price drop',
                            style: TextStyle(
                              color: DiskonGameColors.deepMidnight,
                              fontSize: 13 * s,
                              fontWeight: FontWeight.w800,
                              height: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Sparkle kecil di kiri atas.
                Positioned(
                  top: 26 * s,
                  left: 18 * s,
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 26 * s,
                    color: DiskonGameColors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
