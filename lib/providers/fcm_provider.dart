import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/fcm_service.dart';
import '../services/notification_service.dart';
import 'auth_provider.dart';
import 'realtime_promo_provider.dart';

/// State global FCM DiGi.
///
/// Provider ini menjembatani [AuthProvider] dan [FcmService]:
/// token perangkat hanya didaftarkan ke server setelah pengguna login,
/// dan dicabut kembali sebelum sesi backend dicabut saat logout.
class FcmProvider extends ChangeNotifier {
  FcmProvider({FcmService? fcmService})
    : _fcmService = fcmService ?? FcmService();

  static const String _prefsTokenKey = 'digi_fcm_registered_token';
  static const String _prefsUserIdKey = 'digi_fcm_registered_user_id';

  final FcmService _fcmService;

  AuthProvider? _auth;
  RealtimePromoProvider? _realtime;

  String _statusMessage = 'FCM belum diinisialisasi';
  String? _fcmToken;
  bool _isRegistered = false;
  bool _isInitializing = false;
  bool _serviceInitialized = false;
  bool _disposed = false;

  Map<String, dynamic>? _lastForegroundData;
  Map<String, dynamic>? _pendingOpenedNotification;

  String? _lastSessionToken;
  bool _wasLoggedIn = false;

  Future<void>? _syncInProgress;
  bool _syncQueued = false;
  bool _forceNextSync = false;

  String get statusMessage => _statusMessage;
  String? get fcmToken => _fcmToken;
  bool get isRegistered => _isRegistered;
  bool get isInitializing => _isInitializing;
  Map<String, dynamic>? get lastForegroundData => _lastForegroundData;
  Map<String, dynamic>? get pendingOpenedNotification =>
      _pendingOpenedNotification;

  /// Hubungkan handler FCM dengan provider promo/notifikasi yang sudah ada,
  /// sehingga pesan foreground dan ketukan notifikasi masuk ke jalur yang
  /// sama dengan Socket.IO dan tidak terhitung dua kali.
  void bindRealtimeProvider(RealtimePromoProvider provider) {
    _realtime = provider;
  }

  void attach(AuthProvider auth) {
    if (identical(_auth, auth)) return;
    detach();
    _auth = auth;
    auth.beforeSignOut = _unregisterBeforeSignOut;
    auth.addListener(_handleAuthChanged);
    unawaited(_syncWithAuth());
  }

  void detach() {
    final auth = _auth;
    if (auth != null) {
      auth.removeListener(_handleAuthChanged);
      auth.beforeSignOut = null;
    }
    _auth = null;
  }

  Future<void> initialize() async {
    if (_serviceInitialized || _isInitializing) return;
    _isInitializing = true;
    _notify();

    try {
      await NotificationService().init();
      await _fcmService.initialize(
        onMessage: _handleForegroundMessage,
        onMessageOpenedApp: _handleOpenedMessage,
        onTokenRefresh: _handleTokenRefresh,
      );
      _serviceInitialized = true;
      _statusMessage = 'Menunggu login untuk mendaftarkan token FCM';
      await _syncWithAuth();
    } catch (e) {
      debugPrint('FcmProvider: inisialisasi FCM gagal: $e');
      _statusMessage = 'Gagal menginisialisasi FCM';
    } finally {
      _isInitializing = false;
      _notify();
    }
  }

  void _handleAuthChanged() {
    unawaited(_syncWithAuth());
  }

  Future<void> _syncWithAuth() {
    if (_disposed || _auth == null) return Future<void>.value();

    final running = _syncInProgress;
    if (running != null) {
      _syncQueued = true;
      return running;
    }

    late final Future<void> future;
    future = _runSyncLoop().whenComplete(() {
      if (identical(_syncInProgress, future)) {
        _syncInProgress = null;
      }
    });
    _syncInProgress = future;
    return future;
  }

  Future<void> _runSyncLoop() async {
    do {
      _syncQueued = false;
      final force = _forceNextSync;
      _forceNextSync = false;
      await _syncOnce(force: force);
    } while (_syncQueued && !_disposed && _auth != null);
  }

  Future<void> _syncOnce({required bool force}) async {
    final auth = _auth;
    if (auth == null || _disposed) return;

    final sessionToken = auth.sessionToken?.trim();
    final userId = _backendUserId(auth);
    final loggedIn =
        auth.isLoggedIn &&
        sessionToken != null &&
        sessionToken.isNotEmpty &&
        userId != null;

    if (!loggedIn) {
      if (_wasLoggedIn && _lastSessionToken != null && _fcmToken != null) {
        await auth.unregisterFcmToken(
          _fcmToken!,
          sessionToken: _lastSessionToken,
        );
        await _clearRegisteredPrefs();
      }
      _wasLoggedIn = false;
      _lastSessionToken = null;
      _isRegistered = false;
      if (_serviceInitialized) {
        _statusMessage = 'Menunggu login untuk mendaftarkan token FCM';
      }
      _notify();
      return;
    }

    _wasLoggedIn = true;
    _lastSessionToken = sessionToken;

    var token = _fcmToken;
    if (token == null || token.isEmpty) {
      token = await _fcmService.getToken();
      if (token == null || token.isEmpty) {
        _statusMessage = 'Gagal mendapatkan FCM token';
        _notify();
        return;
      }
      _fcmToken = token;
    }

    if (!force && await _isAlreadyRegistered(token, userId)) {
      _isRegistered = true;
      _statusMessage = 'Push notification siap diterima';
      _notify();
      return;
    }

    final success = await auth.registerFcmToken(
      token,
      sessionToken: sessionToken,
    );
    if (success) {
      await _saveRegisteredPrefs(token, userId);
      _isRegistered = true;
      _statusMessage = 'Push notification siap diterima';
    } else {
      _isRegistered = false;
      _statusMessage = 'Gagal mendaftarkan token FCM ke server DiGi';
    }
    _notify();
  }

  int? _backendUserId(AuthProvider auth) {
    final raw = auth.emailUser?['id'];
    if (raw is int) return raw;
    return int.tryParse(raw?.toString() ?? '');
  }

  Future<void> _unregisterBeforeSignOut() async {
    final auth = _auth;
    final sessionToken = _lastSessionToken ?? auth?.sessionToken;
    var token = _fcmToken;
    token ??= await _fcmService.getToken();

    if (auth != null &&
        sessionToken != null &&
        sessionToken.isNotEmpty &&
        token != null &&
        token.isNotEmpty) {
      await auth.unregisterFcmToken(token, sessionToken: sessionToken);
    }

    await _clearRegisteredPrefs();
    _wasLoggedIn = false;
    _lastSessionToken = null;
    _isRegistered = false;
    _notify();
  }

  Future<bool> _isAlreadyRegistered(String token, int userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_prefsTokenKey) == token &&
          prefs.getInt(_prefsUserIdKey) == userId;
    } catch (_) {
      return false;
    }
  }

  Future<void> _saveRegisteredPrefs(String token, int userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsTokenKey, token);
      await prefs.setInt(_prefsUserIdKey, userId);
    } catch (_) {
      // Cache lokal bersifat opsional; server tetap sumber data token.
    }
  }

  Future<void> _clearRegisteredPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsTokenKey);
      await prefs.remove(_prefsUserIdKey);
    } catch (_) {
      // Abaikan kegagalan cache lokal.
    }
  }

  void _handleTokenRefresh(String newToken) {
    _fcmToken = newToken;
    _forceNextSync = true;
    _notify();
    unawaited(_syncWithAuth());
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final data = FcmService.dataFromMessage(message);
    _lastForegroundData = data;
    _notify();

    final realtime = _realtime;
    if (realtime != null) {
      realtime.handleNotificationReceived(data, fromFcm: true);
    } else {
      unawaited(
        NotificationService().showFcmNotification(
          title: data['title']?.toString() ?? 'Notifikasi DiGi',
          body: data['body']?.toString() ?? '',
          dedupeId: FcmService.notificationIdFromMessage(message),
        ),
      );
    }
  }

  void _handleOpenedMessage(RemoteMessage message) {
    final data = FcmService.dataFromMessage(message);
    _pendingOpenedNotification = data;
    _notify();
    _realtime?.acknowledgeNotification(data);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    detach();
    _fcmService.clearHandlers();
    super.dispose();
  }
}
