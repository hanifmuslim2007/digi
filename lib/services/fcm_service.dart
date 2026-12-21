import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';
import 'notification_service.dart';

typedef FcmMessageHandler = void Function(RemoteMessage message);
typedef FcmTokenRefreshHandler = void Function(String newToken);

/// Jembatan Flutter dengan Firebase Cloud Messaging.
///
/// Service ini hanya mengurus platform FCM (izin, token perangkat, dan
/// stream pesan). Pendaftaran token ke server serta perubahan state UI
/// dilakukan oleh `FcmProvider`.
class FcmService {
  FcmService._internal();
  static final FcmService _instance = FcmService._internal();
  factory FcmService() => _instance;

  // Diakses malas (getter) agar pembuatan service/provider tidak langsung
  // menyentuh Firebase sebelum `Firebase.initializeApp()` selesai.
  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  bool _initialized = false;
  FcmMessageHandler? _onMessage;
  FcmMessageHandler? _onMessageOpenedApp;
  FcmTokenRefreshHandler? _onTokenRefresh;

  bool get _didukung =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Daftarkan handler background. Fungsi [handler] harus top-level
  /// function dengan anotasi `@pragma('vm:entry-point')` di `main.dart`.
  static void registerBackgroundHandler(
    Future<void> Function(RemoteMessage) handler,
  ) {
    if (!kIsWeb && defaultTargetPlatform != TargetPlatform.android) return;
    FirebaseMessaging.onBackgroundMessage(handler);
  }

  /// Dipanggil dari isolate background oleh handler top-level di `main.dart`.
  static Future<void> handleBackgroundMessage(RemoteMessage message) async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (_) {
      try {
        await Firebase.initializeApp();
      } catch (_) {
        // Tanpa Firebase di isolate ini, pesan notification payload tetap
        // dapat ditampilkan sistem sebagai tray notification.
      }
    }

    debugPrint('FCM background diterima: ${message.messageId}');

    // Pesan berisi notification payload biasanya sudah ditampilkan sistem.
    // Tampilkan lokal hanya untuk pesan data-only yang membawa title/body.
    if (message.notification != null) return;
    final title = message.data['title']?.toString();
    final body = message.data['body']?.toString() ?? '';
    if (title == null || title.isEmpty) return;

    final notifications = NotificationService();
    await notifications.init();
    await notifications.showFcmNotification(
      title: title,
      body: body,
      dedupeId: notificationIdFromMessage(message),
    );
  }

  void setHandlers({
    FcmMessageHandler? onMessage,
    FcmMessageHandler? onMessageOpenedApp,
    FcmTokenRefreshHandler? onTokenRefresh,
  }) {
    if (onMessage != null) _onMessage = onMessage;
    if (onMessageOpenedApp != null) _onMessageOpenedApp = onMessageOpenedApp;
    if (onTokenRefresh != null) _onTokenRefresh = onTokenRefresh;
  }

  void clearHandlers() {
    _onMessage = null;
    _onMessageOpenedApp = null;
    _onTokenRefresh = null;
  }

  Future<void> initialize({
    FcmMessageHandler? onMessage,
    FcmMessageHandler? onMessageOpenedApp,
    FcmTokenRefreshHandler? onTokenRefresh,
  }) async {
    setHandlers(
      onMessage: onMessage,
      onMessageOpenedApp: onMessageOpenedApp,
      onTokenRefresh: onTokenRefresh,
    );
    if (_initialized || !_didukung) {
      _initialized = true;
      return;
    }
    _initialized = true;

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint('Status izin FCM: ${settings.authorizationStatus}');

    FirebaseMessaging.onMessage.listen((message) {
      debugPrint('FCM foreground: ${message.notification?.title}');
      final handler = _onMessage;
      if (handler != null) {
        handler(message);
      } else {
        unawaited(_showForegroundMessage(message));
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('FCM dibuka dari tray: ${message.messageId}');
      _onMessageOpenedApp?.call(message);
    });

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint(
        'FCM membuka aplikasi dari terminated: ${initialMessage.messageId}',
      );
      _onMessageOpenedApp?.call(initialMessage);
    }

    // Token lama yang dipakai server adalah registration token. API baru
    // `onRegistered` memberikan Installation ID (FID), bukan token tujuan
    // pada FCM HTTP v1, sehingga stream token tetap dipakai di sini.
    // ignore: deprecated_member_use
    _messaging.onTokenRefresh.listen((newToken) {
      debugPrint('FCM token diperbarui');
      _onTokenRefresh?.call(newToken);
    });
  }

  Future<void> _showForegroundMessage(RemoteMessage message) async {
    final notifications = NotificationService();
    await notifications.init();
    await notifications.showFcmNotification(
      title:
          message.notification?.title ??
          message.data['title']?.toString() ??
          'Notifikasi DiGi',
      body:
          message.notification?.body ?? message.data['body']?.toString() ?? '',
      dedupeId: notificationIdFromMessage(message),
    );
  }

  /// Ambil registration token perangkat ini untuk didaftarkan ke server.
  ///
  /// Tetap memakai `getToken()` karena payload FCM HTTP v1 pada server DiGi
  /// membutuhkan registration token pada field `token`.
  Future<String?> getToken() async {
    if (!_didukung) return null;
    // ignore: deprecated_member_use
    final token = await _messaging.getToken();
    debugPrint(
      token == null ? 'FCM token kosong' : 'FCM token berhasil diambil',
    );
    return token;
  }

  /// ID notifikasi backend (`notifications.id`) dari data payload FCM.
  static int? notificationIdFromMessage(RemoteMessage message) {
    final raw = message.data['notification_id'] ?? message.data['id'];
    return int.tryParse(raw?.toString() ?? '');
  }

  /// Normalisasi pesan FCM menjadi bentuk yang sama dengan payload
  /// Socket.IO `notification:received`, agar dapat memakai jalur yang sama
  /// di `RealtimePromoProvider`.
  static Map<String, dynamic> dataFromMessage(RemoteMessage message) {
    final data = message.data;
    return <String, dynamic>{
      'id': notificationIdFromMessage(message),
      'title':
          message.notification?.title ??
          data['title']?.toString() ??
          'Notifikasi DiGi',
      'body': message.notification?.body ?? data['body']?.toString() ?? '',
      'target': data['target']?.toString() ?? 'all',
      'timestamp': data['timestamp']?.toString() ?? '',
      'screen': data['screen']?.toString() ?? 'alerts',
    };
  }
}
