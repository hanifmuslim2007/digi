import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

typedef PromoHandler = void Function(Map<String, dynamic> data);
typedef PromoHistoryHandler = void Function(List<dynamic> data);
typedef NotificationHandler = void Function(Map<String, dynamic> data);

/// Koneksi Socket.IO global untuk fitur flash sale realtime.
///
/// Kontrak event dengan server Node.js:
/// - client -> server : `promo:send`     {gameTitle, discount, store, timestamp}
/// - server -> client : `promo:received` payload yang sama, di-broadcast ke
///   semua client kecuali pengirim
/// - server -> client : `promo:history`  daftar promo terakhir saat client
///   baru terhubung (opsional, tergantung server)
/// - server -> client : `notification:received` notifikasi admin dari
///   endpoint internal backend PHP
///
/// Jika nama event di server berbeda, cukup ubah tiga konstanta di bawah.
class SocketService {
  SocketService._internal();
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;

  static const String sendEvent = 'promo:send';
  static const String receivedEvent = 'promo:received';
  static const String historyEvent = 'promo:history';
  static const String notificationReceivedEvent = 'notification:received';
  static const String notificationHistoryEvent = 'notification:history';

  io.Socket? _socket;
  String? _serverUrl;
  PromoHandler? _onPromoReceived;
  PromoHistoryHandler? _onHistory;
  NotificationHandler? _onNotificationReceived;
  PromoHistoryHandler? _onNotificationHistory;
  VoidCallback? _onConnected;
  VoidCallback? _onDisconnected;

  bool get isConnected => _socket?.connected ?? false;

  void connect({
    required String serverUrl,
    required PromoHandler onPromoReceived,
    PromoHistoryHandler? onHistory,
    NotificationHandler? onNotificationReceived,
    PromoHistoryHandler? onNotificationHistory,
    VoidCallback? onConnected,
    VoidCallback? onDisconnected,
  }) {
    connectIfNeeded(
      serverUrl: serverUrl,
      onPromoReceived: onPromoReceived,
      onHistory: onHistory,
      onNotificationReceived: onNotificationReceived,
      onNotificationHistory: onNotificationHistory,
      onConnected: onConnected,
      onDisconnected: onDisconnected,
    );
  }

  /// Global atau session-scope: aman dipanggil ulang dari halaman lain.
  void connectIfNeeded({
    required String serverUrl,
    required PromoHandler onPromoReceived,
    PromoHistoryHandler? onHistory,
    NotificationHandler? onNotificationReceived,
    PromoHistoryHandler? onNotificationHistory,
    VoidCallback? onConnected,
    VoidCallback? onDisconnected,
  }) {
    _serverUrl = serverUrl;
    _onPromoReceived = onPromoReceived;
    _onHistory = onHistory;
    _onNotificationReceived = onNotificationReceived;
    _onNotificationHistory = onNotificationHistory;
    _onConnected = onConnected;
    _onDisconnected = onDisconnected;

    // Jika socket sudah ada dan connected: jangan buat koneksi baru,
    // cukup panggil onConnected agar UI halaman baru ikut update.
    if (_socket != null && _socket!.connected) {
      _onConnected?.call();
      return;
    }

    // Jika socket ada tapi tidak connected (state nyangkut), reset dulu.
    if (_socket != null) {
      try {
        _socket!.disconnect();
        _socket!.dispose();
      } catch (_) {}
      _socket = null;
    }

    _socket = io.io(
      serverUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(100)
          .setReconnectionDelay(1000)
          .build(),
    );

    _bindCoreListeners();
    _bindBusinessListeners();

    _socket!.connect();
  }

  void _bindCoreListeners() {
    final s = _socket;
    if (s == null) return;

    s.off('connect');
    s.off('disconnect');
    s.off('connect_error');
    s.off('error');

    s.onConnect((_) {
      log('Socket connected: ${s.id}');
      _onConnected?.call();
    });

    s.onDisconnect((_) {
      log('Socket disconnected');
      _onDisconnected?.call();
    });

    s.onConnectError((data) {
      log('Connect error: $data');
      // Anggap disconnected agar UI tidak "nyangkut hijau".
      _onDisconnected?.call();
    });

    s.onError((data) {
      log('Socket error: $data');
    });
  }

  void _bindBusinessListeners() {
    final s = _socket;
    if (s == null) return;

    s.off(receivedEvent);
    s.on(receivedEvent, (data) {
      if (data is Map) {
        _onPromoReceived?.call(Map<String, dynamic>.from(data));
      }
    });

    s.off(historyEvent);
    s.on(historyEvent, (data) {
      if (data is List) {
        _onHistory?.call(data);
      }
    });

    s.off(notificationReceivedEvent);
    s.on(notificationReceivedEvent, (data) {
      if (data is Map) {
        _onNotificationReceived?.call(Map<String, dynamic>.from(data));
      }
    });

    s.off(notificationHistoryEvent);
    s.on(notificationHistoryEvent, (data) {
      if (data is List) {
        _onNotificationHistory?.call(data);
      }
    });
  }

  void sendPromo(Map<String, dynamic> payload) {
    final s = _socket;
    if (s == null || !s.connected) {
      log('sendPromo diabaikan: socket belum terhubung');
      return;
    }
    s.emit(sendEvent, payload);
  }

  void disconnect() {
    final s = _socket;
    if (s == null) return;

    try {
      s.disconnect();
      s.dispose();
    } catch (e) {
      log('disconnect error: $e');
    } finally {
      _socket = null;
    }
  }

  void reconnect() {
    if (_serverUrl == null || _onPromoReceived == null) return;
    connectIfNeeded(
      serverUrl: _serverUrl!,
      onPromoReceived: _onPromoReceived!,
      onHistory: _onHistory,
      onNotificationReceived: _onNotificationReceived,
      onNotificationHistory: _onNotificationHistory,
      onConnected: _onConnected,
      onDisconnected: _onDisconnected,
    );
  }
}
