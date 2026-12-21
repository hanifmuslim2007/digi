import 'package:flutter/material.dart';

import '../config/brand_colors.dart';
import '../widgets/brand_action_button.dart';
import '../widgets/diskon_game_logo.dart';
import '../widgets/onboarding_illustration.dart';
import 'login_page.dart';

/// Onboarding Diskon Game — muncul setelah Splash Screen bagi
/// pengguna yang belum login.
///
/// Atas: logo kecil + nama aplikasi. Tengah: ilustrasi gaming/diskon
/// di atas gradasi ungu. Bawah: headline, subheadline, dua tombol
/// (Get Started / I Already Have an Account), dan teks persetujuan
/// Terms of Service & Privacy Policy — tanpa checkbox atau popup.
///
/// Callback [onGetStarted] / [onAlreadyHaveAccount] hanya dipakai
/// untuk pengujian; secara default tombol menavigasi ke halaman
/// autentikasi yang sudah ada ([LoginPage]): tab Daftar untuk
/// pengguna baru, tab Masuk untuk pengguna lama.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    this.onGetStarted,
    this.onAlreadyHaveAccount,
  });

  final VoidCallback? onGetStarted;
  final VoidCallback? onAlreadyHaveAccount;

  void _getStarted(BuildContext context) {
    if (onGetStarted != null) {
      onGetStarted!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LoginPage(initialRegister: true),
      ),
    );
  }

  void _alreadyHaveAccount(BuildContext context) {
    if (onAlreadyHaveAccount != null) {
      onAlreadyHaveAccount!();
      return;
    }
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: DiskonGameColors.onboardingGradient,
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;

              // Ukuran dihitung dari viewport (bukan pixel mati per
              // perangkat) dan dibatasi agar tidak ekstrem di layar
              // yang sangat kecil/besar.
              final illustrationHeight = (height * 0.26).clamp(150.0, 240.0);
              final headlineSize = (width * 0.086).clamp(27.0, 34.0);

              // Perkiraan jumlah baris subheadline dari lebar layar,
              // agar ruang tersisa untuk tombol tidak meleset jauh.
              final subLines = (106 / ((width - 48) / 7.5).clamp(28.0, 48.0))
                  .ceil()
                  .clamp(3, 5);

              // Sisa ruang menjadi jarak sebelum tombol, sehingga
              // tombol berada di area bawah pada layar tinggi dan
              // halaman tetap bisa digulir pada layar pendek.
              final estimatedContent =
                  (height * 0.028).clamp(14.0, 28.0) + // padding atas
                  markHeight + // logo
                  (height * 0.020).clamp(10.0, 20.0) +
                  illustrationHeight +
                  (height * 0.016).clamp(8.0, 16.0) +
                  headlineSize * 1.12 * 2 + // headline maks. 2 baris
                  12 +
                  15 * 1.5 * subLines +
                  28 +
                  buttonHeight * 2 +
                  12 +
                  16 +
                  12 * 1.45 * 2 + // terms, maks. 2 baris
                  24; // padding bawah
              final gapBeforeButtons = (height - estimatedContent).clamp(
                12.0,
                120.0,
              );

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: height),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: (height * 0.028).clamp(14.0, 28.0)),
                      _FadeIn(
                        delayMs: 0,
                        child: const Center(
                          child: DiskonGameLogo(
                            markSize: 38,
                            fontSize: 20,
                            onDark: true,
                          ),
                        ),
                      ),
                      SizedBox(height: (height * 0.020).clamp(10.0, 20.0)),
                      _FadeIn(
                        delayMs: 120,
                        child: SizedBox(
                          height: illustrationHeight,
                          child: const OnboardingIllustration(),
                        ),
                      ),
                      SizedBox(height: (height * 0.016).clamp(8.0, 16.0)),
                      _FadeIn(
                        delayMs: 240,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 360),
                            child: Text(
                              'Your Games. Better Prices.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: DiskonGameColors.deepMidnight,
                                fontSize: headlineSize,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.8,
                                height: 1.12,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _FadeIn(
                        delayMs: 340,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 360),
                            child: Text(
                              'Discover amazing game deals, track price '
                              'drops, and never miss your favorite games '
                              'at the best prices.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: DiskonGameColors.mutedOnLight,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: gapBeforeButtons),
                      _FadeIn(
                        delayMs: 440,
                        child: Align(
                          alignment: Alignment.center,
                          child: SizedBox(
                            width: (width - 48).clamp(0.0, 430.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                BrandActionButton(
                                  label: 'Get Started',
                                  onPressed: () => _getStarted(context),
                                ),
                                const SizedBox(height: 12),
                                BrandActionButton(
                                  label: 'I Already Have an Account',
                                  variant: BrandActionButtonVariant.secondary,
                                  onPressed: () => _alreadyHaveAccount(context),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _FadeIn(delayMs: 540, child: const _TermsText()),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  static const double markHeight = 44;
  static const double buttonHeight = 56;
}

/// Teks persetujuan di bawah tombol: kecil, abu keunguan, dengan
/// "Terms of Service" dan "Privacy Policy" bergaya tautan.
/// Tanpa checkbox dan tanpa popup.
class _TermsText extends StatelessWidget {
  const _TermsText();

  @override
  Widget build(BuildContext context) {
    const linkStyle = TextStyle(
      color: DiskonGameColors.primaryPurple,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: DiskonGameColors.primaryPurple,
    );
    return Text.rich(
      TextSpan(
        style: const TextStyle(
          color: DiskonGameColors.mutedOnLight,
          fontSize: 12,
          height: 1.45,
        ),
        children: const [
          TextSpan(text: 'By continuing, you agree to our '),
          TextSpan(text: 'Terms of Service', style: linkStyle),
          TextSpan(text: ' and '),
          TextSpan(text: 'Privacy Policy', style: linkStyle),
          TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// Animasi masuk halus (fade + naik sedikit) dengan jeda per elemen.
class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.child, required this.delayMs});

  final Widget child;
  final int delayMs;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 550 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, animatedChild) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 14),
            child: animatedChild,
          ),
        );
      },
      child: child,
    );
  }
}
