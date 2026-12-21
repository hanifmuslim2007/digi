import 'package:flutter/material.dart';

import '../config/brand_colors.dart';

enum BrandActionButtonVariant { primary, secondary }

/// Tombol utama halaman awal Diskon Game (Onboarding).
///
/// Varian [BrandActionButtonVariant.primary]: ungu utama dengan teks
/// putih. Varian [BrandActionButtonVariant.secondary]: lavender
/// terang dengan teks gelap. Keduanya setinggi 56dp dengan radius
/// besar dan efek ripple/pressed bawaan [FilledButton]. Lebarnya
/// mengikuti parent — bungkus dengan `Column` stretch atau
/// `SizedBox(width: double.infinity)` agar tombol sama lebar.
class BrandActionButton extends StatelessWidget {
  const BrandActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = BrandActionButtonVariant.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final BrandActionButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final isPrimary = variant == BrandActionButtonVariant.primary;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: isPrimary
            ? DiskonGameColors.primaryPurple
            : DiskonGameColors.lightLavender,
        foregroundColor: isPrimary
            ? DiskonGameColors.white
            : DiskonGameColors.deepMidnight,
        disabledBackgroundColor: DiskonGameColors.paleLavender,
        disabledForegroundColor: DiskonGameColors.mutedOnLight,
        elevation: isPrimary ? 2 : 0,
        shadowColor: DiskonGameColors.darkPurple.withValues(alpha: 0.35),
        minimumSize: const Size.fromHeight(56),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
