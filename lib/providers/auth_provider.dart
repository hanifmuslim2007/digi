import 'dart:async';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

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
/// Alurnya: Google Sign-In v7 -> Firebase Auth -> ID Token -> login.php.
class AuthProvider extends ChangeNotifier {
  AuthProvider({FirebaseAuth? auth, GoogleSignIn? googleSignIn, Dio? dio})
    : _auth = auth ?? FirebaseAuth.instance,
      _googleSignIn = googleSignIn ?? GoogleSignIn.instance,
      _dio = dio ?? Dio();

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final Dio _dio;

  StreamSubscription<User?>? _authSubscription;
  User? _user;
  bool _ready = false;
  bool _signingIn = false;
  String? _error;
  String? _serverMessage;

  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get ready => _ready;
  bool get signingIn => _signingIn;
  String? get error => _error;
  String? get serverMessage => _serverMessage;

  String? get displayName {
    final user = _user;
    if (user == null) return null;
    final nama = user.displayName?.trim();
    if (nama != null && nama.isNotEmpty) return nama;
    final email = user.email;
    return email == null ? 'Pemain DiGi' : email.split('@').first;
  }

  /// Dipanggil sekali dari SplashPage sebelum menentukan halaman awal.
  Future<void> initialize() async {
    // Firebase menyimpan sesi secara lokal, jadi statusnya bisa dibaca
    // sinkron. Splash tidak boleh menunggu plugin Google yang bisa lambat.
    _user = _auth.currentUser;
    _ready = true;
    notifyListeners();
    debugPrint('AuthProvider: currentUser = ${_user?.email ?? "null"}');

    _authSubscription ??= _auth.authStateChanges().listen((user) {
      _user = user;
      _ready = true;
      notifyListeners();
    });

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
      await _auth.signInWithCredential(credential);
      debugPrint('AuthProvider: Firebase = ${_auth.currentUser?.email}');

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
      await _auth.signOut();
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
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Abaikan bila belum ada sesi Google.
    }
    await _auth.signOut();
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
