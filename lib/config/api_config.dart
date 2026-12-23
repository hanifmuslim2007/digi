class ApiConfig {
  static const String host = '192.168.1.6';
  static const String baseUrl = 'http://$host/api_digi';

  /// Server Socket.IO (Node.js) untuk fitur realtime.
  static const String socketUrl = 'http://$host:3000';

  static const String read = '$baseUrl/endpoints/promo/read.php';
  static const String create = '$baseUrl/endpoints/promo/create.php';
  static const String edit = '$baseUrl/endpoints/promo/edit.php';
  static const String delete = '$baseUrl/endpoints/promo/delete.php';
  static const String syncCheapShark =
      '$baseUrl/endpoints/promo/sync_cheapshark.php';
  static const String login = '$baseUrl/endpoints/auth/login.php';
  static const String register = '$baseUrl/endpoints/auth/register.php';
  static const String loginEmail = '$baseUrl/endpoints/auth/login_email.php';
  static const String forgotPassword =
      '$baseUrl/endpoints/auth/forgot_password.php';
  static const String resetPassword =
      '$baseUrl/endpoints/auth/reset_password.php';
  static const String verifyEmail = '$baseUrl/endpoints/auth/verify_email.php';
  static const String resendVerification =
      '$baseUrl/endpoints/auth/resend_verification.php';
  static const String me = '$baseUrl/endpoints/auth/me.php';
  static const String logout = '$baseUrl/endpoints/auth/logout.php';
  static const String createNotification =
      '$baseUrl/endpoints/notifications/admin_create_notification.php';
  static const String myNotifications =
      '$baseUrl/endpoints/notifications/my_notifications.php';

  /// Registrasi/pencabutan token FCM perangkat milik sesi yang login.
  static const String registerFcmToken =
      '$baseUrl/endpoints/notifications/register_fcm_token.php';

  /// Jumlah deal CheapShark yang diambil setiap kali sinkron.
  static const int cheapSharkJumlah = 100;

  static const List<String> platformOptions = [
    'Steam',
    'Epic Games',
    'PlayStation',
    'Xbox',
    'Nintendo Switch',
    'PC',
  ];

  static const List<String> statusOptions = ['aktif', 'nonaktif'];
}
