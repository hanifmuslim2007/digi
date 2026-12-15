import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import 'discover_page.dart';

/// Gerbang masuk DiGi memakai akun Google.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pal = context.palette;

    return Scaffold(
      backgroundColor: pal.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.asset(
                  'assets/brand/digi_app_icon_1024.png',
                  width: 104,
                  height: 104,
                ),
                const SizedBox(height: 22),
                Text(
                  'Selamat datang di DiGi',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: pal.text,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Masuk dengan akun Google agar data promo dan wishlist '
                  'kamu tersimpan di server DiGi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: pal.textMuted,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                if (auth.error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: pal.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: pal.danger),
                    ),
                    child: Text(
                      auth.error!,
                      style: TextStyle(color: pal.danger, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                FilledButton(
                  onPressed: auth.signingIn
                      ? null
                      : () async {
                          final berhasil = await auth.signInWithGoogle();
                          if (!berhasil || !context.mounted) return;

                          debugPrint('LoginPage -> DiscoverPage');
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (_) => const DiscoverPage(),
                            ),
                          );
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: pal.surface,
                    foregroundColor: pal.text,
                    disabledBackgroundColor: pal.surfaceAlt,
                    minimumSize: const Size.fromHeight(54),
                    side: BorderSide(color: pal.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (auth.signingIn)
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: pal.accent,
                            strokeWidth: 2,
                          ),
                        )
                      else
                        Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Text(
                            'G',
                            style: TextStyle(
                              color: Color(0xFF4285F4),
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      const SizedBox(width: 12),
                      Text(
                        auth.signingIn
                            ? 'Memproses...'
                            : 'Masuk dengan Google',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'PLAY MORE. PAY LESS.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: pal.textSubtle,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.4,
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
