import 'dart:async';

import 'package:flutter/foundation.dart';

import '../config/api_config.dart';
import '../models/promo_announcement.dart';
import '../services/notification_service.dart';
import '../services/socket_service.dart';

/// State global fitur flash sale realtime DiGi.
class RealtimePromoProvider extends ChangeNotifier {
  final SocketService _socketService = SocketService();

  final List<PromoAnnouncement> _announcements = [];
  bool _isConnected = false;
  bool _isSender = false;
  String? _role;
  int _notificationCount = 0;
  Map<String, dynamic>? _lastNotification;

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

  void connect() {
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
      onNotificationReceived: (data) {
        final target = data['target']?.toString() ?? 'all';
        if (target != 'all' && target != _role) return;

        _notificationCount++;
        _lastNotification = data;
        notifyListeners();

        unawaited(
          NotificationService().showNotification(
            title: data['title']?.toString() ?? 'Notifikasi DiGi',
            body: data['body']?.toString() ?? '',
          ),
        );
      },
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
    _socketService.disconnect();
    super.dispose();
  }
}
