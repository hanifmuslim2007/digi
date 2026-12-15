import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'config/app_keys.dart';
import 'config/app_theme.dart';
import 'firebase_options.dart';
import 'pages/splash_page.dart';
import 'providers/auth_provider.dart';
import 'providers/promo_game_provider.dart';
import 'providers/realtime_promo_provider.dart';
import 'providers/theme_mode_provider.dart';
import 'providers/wishlist_provider.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('id_ID');
  await NotificationService().init();
  await NotificationService().requestNotificationPermission();
  // Baca preferensi tema sebelum frame pertama agar tidak ada kilatan
  // tema yang salah saat aplikasi dibuka.
  final initialThemeMode = await ThemeModeProvider.loadSavedMode();
  runApp(DigiApp(initialThemeMode: initialThemeMode));
}

class DigiApp extends StatelessWidget {
  const DigiApp({super.key, this.initialThemeMode = ThemeMode.system});

  final ThemeMode initialThemeMode;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => PromoGameProvider()..loadPromos(),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeModeProvider(initialMode: initialThemeMode),
        ),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => RealtimePromoProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
      ],
      child: const _RealtimeRoleSync(child: RootApp()),
    );
  }
}

class RootApp extends StatelessWidget {
  const RootApp({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeModeProvider>().mode;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: scaffoldMessengerKey,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      home: const SplashPage(),
    );
  }
}

/// Menjaga role di RealtimePromoProvider selalu sama dengan AuthProvider.
/// Role baru tersedia setelah sesi dipulihkan/login, jadi sinkronisasi
/// dilakukan lewat listener, bukan sekali di initState halaman.
class _RealtimeRoleSync extends StatefulWidget {
  const _RealtimeRoleSync({required this.child});

  final Widget child;

  @override
  State<_RealtimeRoleSync> createState() => _RealtimeRoleSyncState();
}

class _RealtimeRoleSyncState extends State<_RealtimeRoleSync> {
  AuthProvider? _auth;
  RealtimePromoProvider? _realtime;

  void _syncRole() {
    _realtime?.setRole(_auth?.role);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _auth = context.read<AuthProvider>();
      _realtime = context.read<RealtimePromoProvider>();
      _syncRole();
      _auth!.addListener(_syncRole);
    });
  }

  @override
  void dispose() {
    _auth?.removeListener(_syncRole);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
