import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/brand_colors.dart';
import '../providers/auth_provider.dart';
import '../widgets/diskon_game_logo.dart';
import 'discover_page.dart';
import 'onboarding_page.dart';

/// Splash Screen Diskon Game — halaman loading pertama saat aplikasi
/// dibuka.
///
/// Logo + nama aplikasi tampil di tengah dengan animasi fade/scale,
/// background gradasi lavender terang, dan loading indicator melingkar
/// di bawahnya. Setelah inisialisasi autentikasi selesai, pengguna
/// yang sesinya masih valid langsung diarahkan ke halaman utama;
/// pengguna lain diarahkan ke Onboarding Screen.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  /// Durasi minimum splash tampil — cukup untuk animasi masuk,
  /// tidak membuat pengguna menunggu lama.
  static const _durasiMinimum = Duration(milliseconds: 1350);

  late final AnimationController _animasi = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  late final Animation<double> _fade = CurvedAnimation(
    parent: _animasi,
    curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
  );

  late final Animation<double> _scale = Tween<double>(begin: 0.86, end: 1.0)
      .animate(
        CurvedAnimation(
          parent: _animasi,
          curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
        ),
      );

  late final Animation<double> _fadeProgress = CurvedAnimation(
    parent: _animasi,
    curve: const Interval(0.45, 1.0, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _arahkan());
  }

  @override
  void dispose() {
    _animasi.dispose();
    super.dispose();
  }

  Future<void> _arahkan() async {
    final auth = context.read<AuthProvider>();

    // Init Google sengaja tidak di-await: kalau Play Services/Credential
    // Manager lambat, splash tetap harus berpindah halaman. Status
    // user sudah tersedia sinkron dari FirebaseAuth.currentUser di
    // dalam initialize(), dan sesi email dipulihkan di background.
    unawaited(auth.initialize());

    await Future<void>.delayed(_durasiMinimum);
    if (!mounted) return;

    // Sesi masih valid -> halaman utama. Belum pernah login ->
    // onboarding dulu, baru login/registrasi dari sana.
    final masuk = auth.isLoggedIn;
    debugPrint('Splash -> ${masuk ? "DiscoverPage" : "OnboardingPage"}');
    final halaman = masuk ? const DiscoverPage() : const OnboardingPage();
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute<void>(builder: (_) => halaman));
  }

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.sizeOf(context).width;
    final ukuranMark = (lebar * 0.17).clamp(54.0, 72.0);
    final ukuranTeks = (lebar * 0.08).clamp(26.0, 34.0);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: DiskonGameColors.splashGradient,
        ),
        child: Stack(
          children: [
            // Lingkaran lembut di sudut agar background tidak terasa datar.
            Positioned(
              top: -80,
              left: -70,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: DiskonGameColors.softPurple.withValues(alpha: 0.14),
                ),
              ),
            ),
            Positioned(
              right: -90,
              bottom: -100,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: DiskonGameColors.lightLavender.withValues(alpha: 0.35),
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FadeTransition(
                      opacity: _fade,
                      child: ScaleTransition(
                        scale: _scale,
                        child: DiskonGameLogo(
                          markSize: ukuranMark,
                          fontSize: ukuranTeks,
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),
                    FadeTransition(
                      opacity: _fadeProgress,
                      child: const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          color: DiskonGameColors.primaryPurple,
                          strokeWidth: 3,
                          semanticsLabel: 'Memuat aplikasi',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
