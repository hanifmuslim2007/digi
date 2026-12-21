import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Notifikasi lokal Android untuk promo realtime dan push FCM.
///
/// Ada dua channel yang disiapkan sejak aplikasi dibuka:
/// - flash sale (dari Socket.IO) memakai channel `digi_flash_sale_channel`;
/// - notifikasi admin/push FCM memakai `high_importance_channel` agar sama
///   dengan channel_id pada payload FCM dan default channel di Manifest.
class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  static const String flashSaleChannelId = 'digi_flash_sale_channel';
  static const String flashSaleChannelName = 'Flash Sale DiGi';
  static const String fcmChannelId = 'high_importance_channel';
  static const String fcmChannelName = 'Notifikasi Penting';

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// ID notifikasi yang sudah pernah ditampilkan pada sesi berjalan.
  /// Dipakai agar satu notifikasi admin yang datang melalui Socket.IO dan
  /// FCM secara bersamaan hanya muncul satu kali.
  final Set<int> _shownNotificationIds = <int>{};

  bool get _didukung =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> init() async {
    if (_initialized) return;
    if (!_didukung) {
      _initialized = true;
      return;
    }

    const initializationSettingsAndroid = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
    );
    await _createChannels();
    _initialized = true;
  }

  Future<void> _createChannels() async {
    final android = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return;

    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        flashSaleChannelId,
        flashSaleChannelName,
        description: 'Channel untuk promo flash sale realtime',
        importance: Importance.high,
      ),
    );
    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        fcmChannelId,
        fcmChannelName,
        description: 'Channel untuk notifikasi admin dan push DiGi',
        importance: Importance.max,
      ),
    );
  }

  Future<bool> requestNotificationPermission() async {
    if (!_didukung) return false;
    final android = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted = await android?.requestNotificationsPermission() ?? false;
    debugPrint('Notification permission granted: $granted');
    return granted;
  }

  /// Tandai sebuah ID notifikasi sebagai sudah ditampilkan tanpa
  /// menampilkan apa pun. Dipakai saat tray FCM sudah ditampilkan sistem
  /// dan diketuk pengguna, agar jalur lain tidak menampilkannya lagi.
  bool claimNotification(int? notificationId) {
    return _claimNotificationId(notificationId);
  }

  bool _claimNotificationId(int? notificationId) {
    if (notificationId == null) return true;
    if (!_shownNotificationIds.add(notificationId)) return false;

    // Batasi riwayat pencegahan duplikat agar set tidak tumbuh terus.
    while (_shownNotificationIds.length > 200) {
      _shownNotificationIds.remove(_shownNotificationIds.first);
    }
    return true;
  }

  /// Notifikasi lokal bawaan (flash sale dari Socket.IO).
  Future<void> showNotification({
    required String title,
    required String body,
    int? dedupeId,
  }) {
    return _show(
      title: title,
      body: body,
      channelId: flashSaleChannelId,
      channelName: flashSaleChannelName,
      channelDescription: 'Channel untuk promo flash sale realtime',
      importance: Importance.high,
      dedupeId: dedupeId,
    );
  }

  /// Notifikasi dari push FCM/pesan admin (channel penting).
  Future<void> showFcmNotification({
    required String title,
    required String body,
    int? dedupeId,
  }) {
    return _show(
      title: title,
      body: body,
      channelId: fcmChannelId,
      channelName: fcmChannelName,
      channelDescription: 'Channel untuk notifikasi admin dan push DiGi',
      importance: Importance.max,
      dedupeId: dedupeId,
    );
  }

  Future<void> _show({
    required String title,
    required String body,
    required String channelId,
    required String channelName,
    required String channelDescription,
    required Importance importance,
    int? dedupeId,
  }) async {
    if (!_didukung || !_claimNotificationId(dedupeId)) return;

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: importance,
      priority: Priority.high,
      playSound: true,
      onlyAlertOnce: dedupeId != null,
    );

    await flutterLocalNotificationsPlugin.show(
      id: dedupeId ?? DateTime.now().millisecondsSinceEpoch % 2147483647,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(android: androidDetails),
    );
  }
}
