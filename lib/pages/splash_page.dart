import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../config/brand_colors.dart';
import '../providers/auth_provider.dart';
import '../widgets/diskon_game_logo.dart';
import 'discover_page.dart';
import 'onboarding_page.dart';

/// Splash Screen Diskon Game — halaman loading pertama saat aplikasi
/// dibuka.
///
/// Logo + nama aplikasi tampil di tengah di atas mesh gradasi ungu pekat
/// ke lavender terang dengan loading indicator putih kontras di bawahnya.
/// Setelah inisialisasi autentikasi selesai, pengguna yang sesinya masih
/// valid langsung diarahkan ke halaman utama; pengguna lain diarahkan
/// ke Onboarding Screen.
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
  );

  bool _animasiDimulai = false;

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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_animasiDimulai) return;
    _animasiDimulai = true;
    // Hormati prefers-reduced-motion dengan melewati transisi masuk.
    if (MediaQuery.disableAnimationsOf(context)) {
      _animasi.value = 1.0;
    } else {
      _animasi.forward();
    }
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

    // Bagian atas gelap dan bawah terang, jadi ikon status bar diset terang
    // sementara navigation bar bawah tetap gelap agar kontras terjaga.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: DiskonGameColors.splashBottomBase,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: DiskonGameColors.splashTopMidnight,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(painter: _SplashMeshPainter()),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 24,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - 48).clamp(
                          0.0,
                          double.infinity,
                        ),
                      ),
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
                                  onDark: false,
                                  markColor: DiskonGameColors.white,
                                  wordmarkColor: DiskonGameColors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 36),
                            FadeTransition(
                              opacity: _fadeProgress,
                              child: SizedBox(
                                width: 28,
                                height: 28,
                                child: CircularProgressIndicator(
                                  color: DiskonGameColors.white,
                                  backgroundColor: DiskonGameColors.white
                                      .withValues(alpha: 0.22),
                                  strokeWidth: 3,
                                  semanticsLabel: 'Memuat aplikasi',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Melukis background mesh gradasi ungu pekat ke lavender terang tanpa pola
/// tepi melingkar yang patah memakai kurva stop Gaussian 6 titik.
class _SplashMeshPainter extends CustomPainter {
  const _SplashMeshPainter();

  static const List<double> _gaussianStops = [0.0, 0.20, 0.40, 0.60, 0.80, 1.0];
  static const List<double> _gaussianWeights = [
    1.0,
    0.86,
    0.56,
    0.27,
    0.08,
    0.0,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;

    final basePaint = Paint()
      ..shader = DiskonGameColors.splashGradient.createShader(rect);
    canvas.drawRect(rect, basePaint);

    // Kubah gelap atas untuk membentuk siluet V lembut di tengah layar.
    _drawGaussianLobe(
      canvas,
      size,
      cx: 0.46,
      cy: 0.12,
      rx: 0.65,
      ry: 0.44,
      color: DiskonGameColors.splashTopDeep,
      peakAlpha: 0.96,
    );
    _drawGaussianLobe(
      canvas,
      size,
      cx: 0.46,
      cy: 0.42,
      rx: 0.46,
      ry: 0.30,
      color: DiskonGameColors.splashCenterLobe,
      peakAlpha: 0.68,
    );

    // Sapuan lavender dari sisi kiri dan kanan agar area tengah membentuk V.
    _drawGaussianLobe(
      canvas,
      size,
      cx: -0.05,
      cy: 0.54,
      rx: 0.64,
      ry: 0.40,
      color: DiskonGameColors.splashSideSweepLeft,
      peakAlpha: 0.72,
    );
    _drawGaussianLobe(
      canvas,
      size,
      cx: 1.06,
      cy: 0.56,
      rx: 0.64,
      ry: 0.40,
      color: DiskonGameColors.splashSideSweepRight,
      peakAlpha: 0.70,
    );

    // Pendar lavender terang di area bawah yang menyatu ke layar onboarding.
    _drawGaussianLobe(
      canvas,
      size,
      cx: 0.42,
      cy: 1.04,
      rx: 0.70,
      ry: 0.34,
      color: DiskonGameColors.splashBottomGlow,
      peakAlpha: 0.88,
    );
    _drawGaussianLobe(
      canvas,
      size,
      cx: 0.76,
      cy: 0.88,
      rx: 0.54,
      ry: 0.30,
      color: DiskonGameColors.splashBottomBloom,
      peakAlpha: 0.55,
    );
  }

  void _drawGaussianLobe(
    Canvas canvas,
    Size size, {
    required double cx,
    required double cy,
    required double rx,
    required double ry,
    required Color color,
    required double peakAlpha,
  }) {
    final rxPx = size.width * rx;
    final ryPx = size.height * ry;
    if (rxPx <= 0 || ryPx <= 0) return;

    final colors = [
      for (final weight in _gaussianWeights)
        color.withValues(alpha: peakAlpha * weight),
    ];

    final paint = Paint()
      ..shader = ui.Gradient.radial(
        Offset.zero,
        rxPx,
        colors,
        _gaussianStops,
      );

    canvas.save();
    canvas.translate(size.width * cx, size.height * cy);
    canvas.scale(1.0, ryPx / rxPx);
    canvas.drawRect(
      Rect.fromCircle(center: Offset.zero, radius: rxPx),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SplashMeshPainter oldDelegate) => false;
}
