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

  List<PromoAnnouncement> get announcements => List.unmodifiable(_announcements);
  bool get isConnected => _isConnected;
  bool get isSender => _isSender;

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
      onHistory: (items) {
        _announcements
          ..clear()
          ..addAll(
            items.whereType<Map>().map(
                  (item) => PromoAnnouncement.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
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
  }

  @override
  void dispose() {
    _socketService.disconnect();
    super.dispose();
  }
}
