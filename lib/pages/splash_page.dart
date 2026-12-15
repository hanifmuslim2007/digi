import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import 'discover_page.dart';
import 'login_page.dart';

/// Tampilan awal aplikasi memakai DIGI / Mark dari FigCraft.
/// Splash juga menunggu status login Firebase sebelum memilih halaman.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _arahkan());
  }

  Future<void> _arahkan() async {
    final auth = context.read<AuthProvider>();

    // Init Google sengaja tidak di-await: kalau Play Services/Credential
    // Manager lambat, splash tetap harus berpindah halaman.
    unawaited(auth.initialize());

    // Beri waktu logo tampil. Status user sudah tersedia sinkron dari
    // FirebaseAuth.currentUser di dalam initialize().
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    final masuk = auth.isLoggedIn;
    debugPrint('Splash -> ${masuk ? "DiscoverPage" : "LoginPage"}');
    final halaman = masuk ? const DiscoverPage() : const LoginPage();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => halaman),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return Scaffold(
      backgroundColor: pal.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/brand/digi_mark_320.png',
              width: 120,
              height: 120,
            ),
            const SizedBox(height: 16),
            Text(
              'digi',
              style: TextStyle(
                color: pal.text,
                fontSize: 34,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.5,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                color: pal.accent,
                strokeWidth: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
