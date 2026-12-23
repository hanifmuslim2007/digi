import 'dart:async';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';

/// Gagal saat langkah Google/Firebase/backend, lengkap dengan pesannya.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// State autentikasi global DiGi.
///
/// Google: Google Sign-In v7 -> Firebase Auth -> ID Token -> login.php.
/// Email/password: backend PHP (`register.php`/`login_email.php`) dengan
/// sesi token dari server yang disimpan secara aman di perangkat.
class AuthProvider extends ChangeNotifier {
  static const String _sessionTokenKey = 'digi_email_session_token';
  static const String _emailUserIdKey = 'digi_email_user_id';
  static const String _emailUserNameKey = 'digi_email_user_name';
  static const String _emailUserEmailKey = 'digi_email_user_email';
  static const String _emailUserRoleKey = 'digi_email_user_role';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Map<String, dynamic>? _emailUser;
  String? _sessionToken;
  bool _sendingNotification = false;
  AuthProvider({FirebaseAuth? auth, GoogleSignIn? googleSignIn, Dio? dio})
    : _auth = auth ?? _availableFirebaseAuth(),
      _googleSignIn = googleSignIn ?? GoogleSignIn.instance,
      _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              sendTimeout: const Duration(seconds: 10),
            ),
          );

  final FirebaseAuth? _auth;

  static FirebaseAuth? _availableFirebaseAuth() {
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  FirebaseAuth? get _firebaseAuth => _auth ?? _availableFirebaseAuth();

  final GoogleSignIn _googleSignIn;
  final Dio _dio;

  /// Kait opsional yang dijalankan sebelum sesi backend dicabut pada logout.
  /// Dipakai FcmProvider untuk mencabut token FCM selagi sesi masih berlaku.
  Future<void> Function()? beforeSignOut;

  StreamSubscription<User?>? _authSubscription;
  User? _user;
  bool _ready = false;
  bool _signingIn = false;
  String? _error;
  String? _serverMessage;

  User? get user => _user;
  Map<String, dynamic>? get emailUser => _emailUser;
  bool get hasEmailSession => _emailUser != null;
  String? get sessionToken => _sessionToken;
  String? get role => _emailUser?['role']?.toString();
  bool get isAdmin => role == 'admin';
  bool get sendingNotification => _sendingNotification;
  bool get isLoggedIn => _user != null || _emailUser != null;
  bool get ready => _ready;
  bool get signingIn => _signingIn;
  String? get error => _error;
  String? get serverMessage => _serverMessage;

  /// Kunci lokal milik akun aktif untuk data per-pengguna seperti wishlist.
  String? get accountKey {
    final backendId = _emailUser?['id'];
    if (backendId != null) return 'backend:$backendId';
    final firebaseUser = _user;
    if (firebaseUser != null) return 'firebase:${firebaseUser.uid}';
    final email = _emailUser?['email']?.toString() ?? _user?.email;
    if (email != null && email.isNotEmpty) return 'email:$email';
    return null;
  }

  String? get displayName {
    final user = _user;
    if (user != null) {
      final nama = user.displayName?.trim();
      if (nama != null && nama.isNotEmpty) return nama;
      final email = user.email;
      return email == null ? 'Pemain DiGi' : email.split('@').first;
    }

    final emailUser = _emailUser;
    if (emailUser != null) {
      final nama = emailUser['nama']?.toString().trim();
      if (nama != null && nama.isNotEmpty) return nama;
      final email = emailUser['email']?.toString();
      return email == null ? 'Pemain DiGi' : email.split('@').first;
    }
    return null;
  }

  /// Dipanggil sekali dari SplashPage sebelum menentukan halaman awal.
  Future<void> initialize() async {
    // Firebase menyimpan sesi secara lokal, jadi statusnya bisa dibaca
    // sinkron. Splash tidak boleh menunggu plugin Google yang bisa lambat.
    _user = _firebaseAuth?.currentUser;
    _ready = true;
    notifyListeners();
    debugPrint('AuthProvider: currentUser = ${_user?.email ?? "null"}');

    // Pulihkan sesi email/password (jika ada) dari secure storage.
    unawaited(_restoreEmailSession());

    final firebaseAuth = _firebaseAuth;
    if (firebaseAuth != null) {
      _authSubscription ??= firebaseAuth.authStateChanges().listen((user) {
        _user = user;
        _ready = true;
        notifyListeners();
      });
    }

    try {
      await _googleSignIn.initialize().timeout(const Duration(seconds: 4));
      debugPrint('AuthProvider: Google Sign-In init OK');

      // Silent sign-in dijalankan di background. Null/gagal itu normal
      // kalau belum pernah login, dan tidak boleh menggantung splash.
      final silent = _googleSignIn.attemptLightweightAuthentication();
      if (silent != null) {
        unawaited(
          silent.then(
            (_) {},
            onError: (Object error) {
              debugPrint('AuthProvider: silent sign-in dilewati: $error');
            },
          ),
        );
      }
    } catch (e) {
      debugPrint('AuthProvider: Google Sign-In init dilewati: $e');
    }
  }

  String _pesanEmailError(Object error, String fallback) {
    if (error is AuthFailure) return error.message;
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      if (error.response == null) {
        return 'Tidak bisa menghubungi server DiGi (${ApiConfig.host}). '
            'Pastikan HP dan laptop satu WiFi, XAMPP aktif, dan IP masih benar.';
      }
    }
    return fallback;
  }

  Future<bool> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    if (_signingIn) return false;

    _signingIn = true;
    _error = null;
    _serverMessage = null;
    notifyListeners();

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConfig.register,
        data: {
          'nama': name.trim(),
          'email': email.trim().toLowerCase(),
          'password': password,
        },
      );
      final data = response.data;
      if (data?['success'] != true) {
        throw AuthFailure(data?['message']?.toString() ?? 'Registrasi gagal.');
      }
      _serverMessage = data?['message']?.toString();
      return true;
    } on AuthFailure catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = _pesanEmailError(e, 'Registrasi gagal. Silakan coba lagi.');
      return false;
    } finally {
      _signingIn = false;
      notifyListeners();
    }
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (_signingIn) return false;

    _signingIn = true;
    _error = null;
    _serverMessage = null;
    notifyListeners();

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConfig.loginEmail,
        data: {'email': email.trim().toLowerCase(), 'password': password},
      );
      final data = response.data;
      if (data?['success'] != true) {
        throw AuthFailure(data?['message']?.toString() ?? 'Login gagal.');
      }

      final token = data?['session_token']?.toString() ?? '';
      final userData = data?['data'];
      if (token.isEmpty || userData is! Map) {
        throw const AuthFailure('Token sesi tidak ditemukan dari server.');
      }

      final user = Map<String, dynamic>.from(userData);
      await _saveEmailSession(token, user);
      _serverMessage = data?['message']?.toString();
      debugPrint('AuthProvider: login email berhasil');
      return true;
    } on AuthFailure catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = _pesanEmailError(e, 'Login gagal. Silakan coba lagi.');
      return false;
    } finally {
      _signingIn = false;
      notifyListeners();
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    if (_signingIn) return false;

    _signingIn = true;
    _error = null;
    _serverMessage = null;
    notifyListeners();

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConfig.forgotPassword,
        data: {'email': email.trim().toLowerCase()},
      );
      final data = response.data;
      if (data?['success'] != true) {
        throw AuthFailure(
          data?['message']?.toString() ?? 'Reset password gagal.',
        );
      }
      _serverMessage = data?['message']?.toString();
      return true;
    } on AuthFailure catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = _pesanEmailError(e, 'Reset password gagal. Silakan coba lagi.');
      return false;
    } finally {
      _signingIn = false;
      notifyListeners();
    }
  }

  Future<bool> resendVerification(String email) async {
    if (_signingIn) return false;

    _signingIn = true;
    _error = null;
    _serverMessage = null;
    notifyListeners();

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConfig.resendVerification,
        data: {'email': email.trim().toLowerCase()},
      );
      final data = response.data;
      if (data?['success'] != true) {
        throw AuthFailure(
          data?['message']?.toString() ?? 'Gagal mengirim ulang verifikasi.',
        );
      }
      _serverMessage = data?['message']?.toString();
      return true;
    } on AuthFailure catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = _pesanEmailError(
        e,
        'Gagal mengirim ulang verifikasi. Silakan coba lagi.',
      );
      return false;
    } finally {
      _signingIn = false;
      notifyListeners();
    }
  }

  Future<bool> createNotification({
    required String title,
    required String body,
    required String target,
  }) async {
    final token = _sessionToken;
    if (token == null || token.isEmpty) {
      _error = 'Sesi berakhir. Silakan masuk kembali.';
      notifyListeners();
      return false;
    }
    if (_sendingNotification) return false;

    _sendingNotification = true;
    _error = null;
    _serverMessage = null;
    notifyListeners();

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConfig.createNotification,
        data: {'title': title.trim(), 'body': body.trim(), 'target': target},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final data = response.data;
      if (data?['success'] != true) {
        throw AuthFailure(
          data?['message']?.toString() ?? 'Gagal mengirim notifikasi.',
        );
      }
      _serverMessage = data?['message']?.toString();
      return true;
    } on AuthFailure catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = _pesanEmailError(e, 'Gagal mengirim notifikasi.');
      return false;
    } finally {
      _sendingNotification = false;
      notifyListeners();
    }
  }

  /// Memuat notifikasi akun secara aman tanpa melempar exception untuk kasus
  /// sesi berakhir, gangguan jaringan, atau respons non-JSON (mencegah debugger
  /// pause/ANR pada merged UI thread Android saat membuka halaman Alerts).
  Future<({List<Map<String, dynamic>> rows, String? error})>
  fetchMyNotificationsResult() async {
    final token = _sessionToken;
    if (token == null || token.isEmpty) {
      return (
        rows: const <Map<String, dynamic>>[],
        error: 'Sesi berakhir. Silakan masuk kembali.',
      );
    }
    try {
      final response = await _dio.get<dynamic>(
        ApiConfig.myNotifications,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          validateStatus: (_) => true,
        ),
      );
      final raw = response.data;
      final data = raw is Map ? Map<String, dynamic>.from(raw) : null;
      if (data == null || data['success'] != true) {
        return (
          rows: const <Map<String, dynamic>>[],
          error: data?['message']?.toString() ?? 'Gagal memuat notifikasi.',
        );
      }
      final rawRows = data['data'];
      if (rawRows is! List) {
        return (rows: const <Map<String, dynamic>>[], error: null);
      }
      final rows = rawRows
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
      return (rows: rows, error: null);
    } on DioException catch (e) {
      return (
        rows: const <Map<String, dynamic>>[],
        error: _pesanEmailError(e, 'Gagal memuat notifikasi.'),
      );
    } catch (_) {
      return (
        rows: const <Map<String, dynamic>>[],
        error: 'Gagal memuat notifikasi.',
      );
    }
  }

  Future<List<Map<String, dynamic>>> fetchMyNotifications() async {
    final result = await fetchMyNotificationsResult();
    if (result.error != null) {
      throw Exception(result.error);
    }
    return result.rows;
  }

  /// Daftarkan token FCM perangkat ini pada akun backend yang sedang login.
  /// [sessionToken] boleh diteruskan eksplisit ketika sesi di provider induk
  /// sudah dibersihkan (mis. alur logout), selain itu sesi aktif yang dipakai.
  Future<bool> registerFcmToken(String fcmToken, {String? sessionToken}) {
    return _sendFcmTokenToServer(
      fcmToken,
      action: 'register',
      sessionToken: sessionToken,
    );
  }

  /// Cabut token FCM perangkat ini dari akun yang sedang/baru saja login.
  Future<bool> unregisterFcmToken(String fcmToken, {String? sessionToken}) {
    return _sendFcmTokenToServer(
      fcmToken,
      action: 'unregister',
      sessionToken: sessionToken,
    );
  }

  Future<bool> _sendFcmTokenToServer(
    String fcmToken, {
    required String action,
    String? sessionToken,
  }) async {
    final token = (sessionToken ?? _sessionToken)?.trim();
    if (token == null || token.isEmpty || fcmToken.trim().isEmpty) {
      return false;
    }

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConfig.registerFcmToken,
        data: <String, dynamic>{
          'fcm_token': fcmToken.trim(),
          'platform': 'android',
          'action': action,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data?['success'] == true;
    } catch (e) {
      // Registrasi push bersifat best-effort dan tidak boleh menggagalkan
      // proses login/logout yang berjalan.
      debugPrint('AuthProvider: sinkronisasi token FCM gagal: $e');
      return false;
    }
  }

  Future<void> _saveEmailSession(
    String token,
    Map<String, dynamic> user,
  ) async {
    _emailUser = user;
    _sessionToken = token;
    try {
      await _secureStorage.write(key: _sessionTokenKey, value: token);
    } catch (_) {
      // Token sesi tetap dipertahankan di memori untuk sesi berjalan;
      // kegagalan storage tidak boleh menggagalkan login Google.
      debugPrint('AuthProvider: secure storage write gagal');
    }
    await _cacheEmailUser(user);
  }

  Future<void> _cacheEmailUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    final id = user['id'];
    if (id is int) {
      await prefs.setInt(_emailUserIdKey, id);
    }
    await prefs.setString(_emailUserNameKey, user['nama']?.toString() ?? '');
    await prefs.setString(_emailUserEmailKey, user['email']?.toString() ?? '');
    await prefs.setString(
      _emailUserRoleKey,
      user['role']?.toString() ?? 'user',
    );
  }

  Future<void> _clearEmailSession({bool notify = true}) async {
    _emailUser = null;
    _sessionToken = null;
    try {
      await _secureStorage.delete(key: _sessionTokenKey);
    } catch (_) {
      // Secure storage tidak tersedia pada platform uji; abaikan.
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_emailUserIdKey);
      await prefs.remove(_emailUserNameKey);
      await prefs.remove(_emailUserEmailKey);
      await prefs.remove(_emailUserRoleKey);
    } catch (_) {
      // Abaikan bila preferences tidak tersedia.
    }
    if (notify) notifyListeners();
  }

  Future<void> _restoreEmailSession() async {
    try {
      final token = await _secureStorage.read(key: _sessionTokenKey);
      if (token == null || token.isEmpty) return;
      _sessionToken = token;

      final prefs = await SharedPreferences.getInstance();
      final cachedEmail = prefs.getString(_emailUserEmailKey);
      if (cachedEmail != null && cachedEmail.isNotEmpty) {
        _emailUser = {
          'id': prefs.getInt(_emailUserIdKey),
          'nama': prefs.getString(_emailUserNameKey) ?? '',
          'email': cachedEmail,
          'role': prefs.getString(_emailUserRoleKey) ?? 'user',
        };
        notifyListeners();
      }

      final response = await _dio.get<Map<String, dynamic>>(
        ApiConfig.me,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final data = response.data;
      if (data?['success'] == true && data?['data'] is Map) {
        final user = Map<String, dynamic>.from(data!['data'] as Map);
        _emailUser = user;
        await _cacheEmailUser(user);
        notifyListeners();
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _clearEmailSession();
      }
    } catch (_) {
      // Pemulihan sesi bersifat best-effort dan tidak boleh menggagalkan
      // proses autentikasi Google/Firebase yang sudah berjalan.
    }
  }

  Future<bool> signInWithGoogle() async {
    if (_signingIn) return false;

    _signingIn = true;
    _error = null;
    _serverMessage = null;
    notifyListeners();

    try {
      final account = await _googleSignIn.authenticate();
      debugPrint('AuthProvider: akun Google = ${account.email}');
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthFailure('ID Token tidak ditemukan dari Google.');
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final firebaseAuth = _firebaseAuth;
      if (firebaseAuth == null) {
        throw const AuthFailure('Firebase belum diinisialisasi');
      }
      await firebaseAuth.signInWithCredential(credential);
      debugPrint('AuthProvider: Firebase = ${firebaseAuth.currentUser?.email}');

      await _kirimKeBackend(idToken);
      debugPrint('AuthProvider: login berhasil');
      return true;
    } on AuthFailure catch (e) {
      _error = e.message;
      debugPrint('AuthProvider: login gagal = ${e.message}');
      await _batalkanLogin();
      return false;
    } catch (e) {
      _error = _pesanKegagalan(e);
      debugPrint('AuthProvider: login gagal = $_error');
      await _batalkanLogin();
      return false;
    } finally {
      _signingIn = false;
      notifyListeners();
    }
  }

  Future<void> _kirimKeBackend(String idToken) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConfig.login,
        data: {'id_token': idToken},
      );
      final data = response.data;
      if (data?['success'] != true) {
        throw AuthFailure(
          data?['message']?.toString() ?? 'Backend menolak data login.',
        );
      }
      _serverMessage = data?['message']?.toString();
      debugPrint('AuthProvider: backend = $_serverMessage');

      // Simpan sesi backend (termasuk role) agar endpoint admin dapat
      // memverifikasi pengguna Google yang sama seperti login email.
      final token = data?['session_token']?.toString() ?? '';
      final userData = data?['data'];
      if (token.isNotEmpty && userData is Map) {
        try {
          await _saveEmailSession(token, Map<String, dynamic>.from(userData));
        } catch (_) {
          // Login Google tetap berhasil walaupun penyimpanan sesi gagal.
        }
      }
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        throw AuthFailure(data['message'].toString());
      }
      throw AuthFailure(
        'Tidak bisa menghubungi server DiGi (${ApiConfig.host}). '
        'Pastikan HP dan laptop satu WiFi, XAMPP aktif, dan IP masih benar.',
      );
    }
  }

  /// Kalau backend gagal, sesi Firebase tidak boleh dibiarkan masuk ke aplikasi.
  Future<void> _batalkanLogin() async {
    try {
      await _firebaseAuth?.signOut();
      await _googleSignIn.signOut();
    } catch (_) {
      // Sudah logout atau plugin belum siap; tidak perlu ditampilkan.
    }
  }

  String _pesanKegagalan(Object error) {
    if (error is AuthFailure) return error.message;
    final teks = error.toString();
    if (teks.contains('reauth') || teks.contains('[16]')) {
      return 'SHA-1 perangkat ini belum terdaftar di Firebase. '
          'Daftarkan fingerprint lalu unduh ulang google-services.json.';
    }
    return 'Login Google gagal. $teks';
  }

  Future<void> signOut() async {
    _error = null;
    _serverMessage = null;

    // Cabut token FCM lebih dulu selagi sesi backend masih berlaku;
    // setelah logout.php mencabut sesi, endpoint FCM akan menolak panggilan.
    try {
      await beforeSignOut?.call();
    } catch (_) {
      // Logout lokal tetap dilanjutkan walaupun pembersihan FCM gagal.
    }

    // Cabut sesi email/password di backend bila ada, lalu bersihkan lokal.
    try {
      final token = await _secureStorage.read(key: _sessionTokenKey);
      if (token != null && token.isNotEmpty) {
        try {
          await _dio.post<Map<String, dynamic>>(
            ApiConfig.logout,
            data: const <String, dynamic>{},
            options: Options(headers: {'Authorization': 'Bearer $token'}),
          );
        } catch (_) {
          // Logout lokal tetap dilanjutkan walaupun server tak terjangkau.
        }
      }
    } catch (_) {
      // Abaikan bila secure storage tidak tersedia.
    }
    await _clearEmailSession(notify: false);

    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Abaikan bila belum ada sesi Google.
    }
    await _firebaseAuth?.signOut();
    _user = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
