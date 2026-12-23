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
  /// (subheadline onboarding dan teks footer halaman autentikasi).
  static const Color mutedOnLight = Color(0xFF655B85);

  /// Token warna halaman Masuk/Daftar yang memadukan palet brand ungu
  /// dengan keterbacaan WCAG AA di atas sheet putih.
  static const Color loginHint = Color(0xFF786E98);
  static const Color loginBorder = Color(0xFF8A7FAE);
  static const Color loginDivider = Color(0xFFDDD2F3);
  static const Color loginDisabledText = Color(0xFF554B75);
  static const Color loginError = Color(0xFFB91C1C);
  static const Color loginErrorSurface = Color(0xFFFEF2F2);

  /// Gradasi header Login/Daftar: gelap di pojok kiri atas menuju ungu
  /// utama di tepi sheet putih agar fokus logo dan judul menonjol.
  static const LinearGradient loginHeaderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepMidnight, darkPurple, primaryPurple],
    stops: [0.0, 0.36, 1.0],
  );

  /// Token warna mesh gradasi Splash Screen (gelap di atas, ungu di
  /// tengah sebagai titik fokus logo, dan lavender terang di bawah).
  static const Color splashTopDeep = Color(0xFF0E0723);
  static const Color splashTopMidnight = Color(0xFF170D35);
  static const Color splashUpperIndigo = Color(0xFF2A1657);
  static const Color splashCenterLobe = Color(0xFF442282);
  static const Color splashCenterRoyal = Color(0xFF6437B4);
  static const Color splashSideSweepLeft = Color(0xFF9B75DE);
  static const Color splashSideSweepRight = Color(0xFF9E78E4);
  static const Color splashLowerViolet = Color(0xFF9D78E1);
  static const Color splashBottomLavender = Color(0xFFC9B3F2);
  static const Color splashBottomBase = Color(0xFFD8C5F9);
  static const Color splashBottomBloom = Color(0xFFDCC9FD);
  static const Color splashBottomGlow = Color(0xFFEFE5FF);

  /// Rim tipis di sekeliling ikon gelap pada Splash Screen agar batasnya
  /// tetap kontras terhadap area tengah gradasi ungu.
  static const Color splashMarkBorder = Color(0xFFE2D4FC);

  /// Gradasi dasar vertikal untuk Splash Screen.
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      splashTopMidnight,
      splashUpperIndigo,
      splashCenterRoyal,
      splashLowerViolet,
      splashBottomLavender,
      splashBottomBase,
    ],
    stops: [0.0, 0.22, 0.46, 0.68, 0.88, 1.0],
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
