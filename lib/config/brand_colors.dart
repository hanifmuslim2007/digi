import 'package:flutter/material.dart';

/// Palet brand Diskon Game untuk Splash Screen dan Onboarding Screen.
///
/// Token ini sengaja terpisah dari `AppPalette` di `app_theme.dart`:
/// tema global aplikasi (Discover, Login, Profil) tetap memakai palet
/// yang sudah berjalan, sedangkan halaman awal memakai gradasi ungu
/// ini agar identitas visualnya konsisten di semua mode terang/gelap.
abstract final class DiskonGameColors {
  /// Deep Midnight — teks gelap dan elemen kontras.
  static const Color deepMidnight = Color(0xFF0B0720);

  /// Dark Purple — bagian atas gradasi onboarding.
  static const Color darkPurple = Color(0xFF25134D);

  /// Primary Purple — warna utama tombol dan identitas brand.
  static const Color primaryPurple = Color(0xFF6A2FC8);

  /// Soft Purple — aksen dan highlight.
  static const Color softPurple = Color(0xFF9D71E8);

  /// Light Lavender — elemen pendukung dan tombol sekunder.
  static const Color lightLavender = Color(0xFFD1B8FF);

  /// Pale Lavender — background terang.
  static const Color paleLavender = Color(0xFFF2E9FF);

  static const Color white = Color(0xFFFFFFFF);

  /// Abu keunguan untuk teks sekunder di atas background terang
  /// (subheadline onboarding dan teks Terms of Service).
  static const Color mutedOnLight = Color(0xFF655B85);

  /// Background Splash Screen: putih keunguan lembut dengan
  /// sentuhan gradasi lavender yang sangat tipis.
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [paleLavender, white, white],
    stops: [0.0, 0.55, 1.0],
  );

  /// Background Onboarding Screen: ungu pekat di bagian atas
  /// perlahan melebur ke lavender terang lalu putih di bagian bawah,
  /// sama seperti transisi pada referensi desain.
  static const LinearGradient onboardingGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      darkPurple,
      primaryPurple,
      softPurple,
      lightLavender,
      paleLavender,
      white,
    ],
    stops: [0.0, 0.24, 0.4, 0.55, 0.72, 1.0],
  );
}
