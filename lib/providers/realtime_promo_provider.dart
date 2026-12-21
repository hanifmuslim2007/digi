import 'dart:async';

import 'package:flutter/widgets.dart';

import '../config/api_config.dart';
import '../models/promo_announcement.dart';
import '../services/notification_service.dart';
import '../services/socket_service.dart';

/// State global fitur flash sale realtime DiGi.
class RealtimePromoProvider extends ChangeNotifier with WidgetsBindingObserver {
  final SocketService _socketService = SocketService();

  final List<PromoAnnouncement> _announcements = [];
  bool _isConnected = false;
  bool _isSender = false;
  String? _role;
  int _notificationCount = 0;
  Map<String, dynamic>? _lastNotification;

  /// ID notifikasi admin yang sudah dihitung pada sesi berjalan.
  /// Mencegah satu notifikasi terhitung dua kali ketika masuk melalui
  /// Socket.IO dan FCM pada waktu yang hampir bersamaan.
  final Set<int> _seenNotificationIds = <int>{};

  /// Status foreground aplikasi menentukan jalur tampilan notifikasi admin:
  /// Socket.IO hanya menampilkan popup lokal saat foreground, sedangkan
  /// saat background tampilan diserahkan sepenuhnya kepada tray FCM agar
  /// satu notifikasi tidak muncul dua kali (lokal + tray sistem).
  bool _isForeground = true;
  bool _lifecycleObserved = false;

  List<PromoAnnouncement> get announcements =>
      List.unmodifiable(_announcements);
  bool get isConnected => _isConnected;
  bool get isSender => _isSender;
  String? get role => _role;
  int get notificationCount => _notificationCount;
  Map<String, dynamic>? get lastNotification => _lastNotification;

  void setRole(String? value) {
    if (_role == value) return;
    _role = value;
    notifyListeners();
  }

  void setSender(bool value) {
    if (_isSender == value) return;
    _isSender = value;
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isForeground = state == AppLifecycleState.resumed;
  }

  void connect() {
    if (!_lifecycleObserved) {
      WidgetsBinding.instance.addObserver(this);
      _lifecycleObserved = true;
    }
    _socketService.connect(
      serverUrl: ApiConfig.socketUrl,
      onPromoReceived: (data) {
        final promo = PromoAnnouncement.fromJson(data);
        _announcements.insert(0, promo);
        notifyListeners();

        unawaited(
          NotificationService().showNotification(
            title: 'Flash Sale ${promo.gameTitle}',
            body: 'Diskon ${promo.discount}% di ${promo.store}',
          ),
        );
      },
      onNotificationReceived: handleNotificationReceived,
      onHistory: (items) {
        _announcements
          ..clear()
          ..addAll(
            items.whereType<Map>().map(
              (item) =>
                  PromoAnnouncement.fromJson(Map<String, dynamic>.from(item)),
            ),
          );
        notifyListeners();
      },
      onConnected: () {
        _isConnected = true;
        notifyListeners();
      },
      onDisconnected: () {
        _isConnected = false;
        notifyListeners();
      },
    );
  }

  /// Tangani notifikasi admin dari Socket.IO maupun foreground FCM.
  /// Kedua jalur memakai payload yang sama, yaitu `{id, title, body, target}`.
  ///
  /// Tampilan lokal hanya dilakukan oleh jalur yang berhak pada keadaan
  /// aplikasi saat itu:
  /// - Socket.IO menampilkan popup hanya saat foreground;
  /// - FCM foreground selalu berusaha menampilkan (layanan notifikasi
  ///   mencegah salinan kedua apabila Socket.IO sudah menampilkannya);
  /// - saat background, Socket.IO hanya memperbarui state di dalam
  ///   aplikasi dan membiarkan tray FCM menjadi satu-satunya tampilan.
  void handleNotificationReceived(
    Map<String, dynamic> data, {
    bool fromFcm = false,
  }) {
    if (!_isAudience(data)) return;
    _countNotificationIfNew(data);

    if (!fromFcm && !_isForeground) return;

    unawaited(
      NotificationService().showFcmNotification(
        title: data['title']?.toString() ?? 'Notifikasi DiGi',
        body: data['body']?.toString() ?? '',
        dedupeId: _notificationId(data),
      ),
    );
  }

  /// Tandai notifikasi dari tray FCM yang diketuk pengguna.
  /// Jumlah dihitung (agar halaman Alerts memuat ulang), tetapi notifikasi
  /// lokal tidak ditampilkan lagi karena tray sudah menampilkannya.
  /// ID-nya juga diklaim pada layanan notifikasi supaya jalur Socket.IO
  /// yang datang belakangan tidak menampilkannya sebagai popup kedua.
  void acknowledgeNotification(Map<String, dynamic> data) {
    if (!_isAudience(data)) return;
    _countNotificationIfNew(data);
    NotificationService().claimNotification(_notificationId(data));
  }

  bool _isAudience(Map<String, dynamic> data) {
    final target = data['target']?.toString() ?? 'all';
    return target == 'all' || target == _role;
  }

  bool _countNotificationIfNew(Map<String, dynamic> data) {
    if (!_claimNotificationId(_notificationId(data))) return false;

    _notificationCount++;
    _lastNotification = data;
    notifyListeners();
    return true;
  }

  int? _notificationId(Map<String, dynamic> data) {
    return int.tryParse(data['id']?.toString() ?? '');
  }

  bool _claimNotificationId(int? notificationId) {
    if (notificationId == null) return true;
    if (!_seenNotificationIds.add(notificationId)) return false;

    while (_seenNotificationIds.length > 200) {
      _seenNotificationIds.remove(_seenNotificationIds.first);
    }
    return true;
  }

  void sendPromo({
    required String gameTitle,
    required int discount,
    required String store,
  }) {
    final promo = PromoAnnouncement(
      gameTitle: gameTitle,
      discount: discount,
      store: store,
      timestamp: DateTime.now(),
    );

    _socketService.sendPromo(promo.toJson());
    _announcements.insert(0, promo);
    notifyListeners();

    // Broadcast server mengecualikan pengirim, jadi tampilkan lokal di
    // perangkat pengirim sebagai umpan balik pengiriman.
    unawaited(
      NotificationService().showNotification(
        title: 'Flash Sale ${promo.gameTitle}',
        body: 'Diskon ${promo.discount}% di ${promo.store}',
      ),
    );
  }

  @override
  void dispose() {
    if (_lifecycleObserved) {
      WidgetsBinding.instance.removeObserver(this);
    }
    _socketService.disconnect();
    super.dispose();
  }
}
