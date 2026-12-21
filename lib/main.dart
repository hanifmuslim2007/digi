import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'config/app_keys.dart';
import 'config/app_theme.dart';
import 'firebase_options.dart';
import 'pages/splash_page.dart';
import 'providers/auth_provider.dart';
import 'providers/fcm_provider.dart';
import 'providers/promo_game_provider.dart';
import 'providers/realtime_promo_provider.dart';
import 'providers/theme_mode_provider.dart';
import 'providers/wishlist_provider.dart';
import 'services/fcm_service.dart';
import 'services/notification_service.dart';

/// Handler pesan FCM saat aplikasi di background/terminated.
/// Wajib berupa top-level function agar dapat dipanggil isolate baru.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await FcmService.handleBackgroundMessage(message);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FcmService.registerBackgroundHandler(_firebaseMessagingBackgroundHandler);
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
        ChangeNotifierProvider(create: (_) => FcmProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
      ],
      child: const _FcmSync(child: _RealtimeRoleSync(child: RootApp())),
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

/// Menghubungkan FCM dengan provider autentikasi dan realtime DiGi.
/// Token hanya didaftarkan setelah sesi login tersedia, sedangkan pesan
/// FCM diteruskan ke jalur notifikasi yang sama dengan Socket.IO.
class _FcmSync extends StatefulWidget {
  const _FcmSync({required this.child});

  final Widget child;

  @override
  State<_FcmSync> createState() => _FcmSyncState();
}

class _FcmSyncState extends State<_FcmSync> {
  FcmProvider? _fcm;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fcm = context.read<FcmProvider>();
      _fcm!.bindRealtimeProvider(context.read<RealtimePromoProvider>());
      _fcm!.attach(context.read<AuthProvider>());
      unawaited(_fcm!.initialize());
    });
  }

  @override
  void dispose() {
    _fcm?.detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
