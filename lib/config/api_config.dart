class ApiConfig {
  static const String host = '192.168.1.6';
  static const String baseUrl = 'http://$host/api_digi';

  /// Server Socket.IO (Node.js) untuk fitur realtime.
  static const String socketUrl = 'http://$host:3000';

  static const String read = '$baseUrl/read.php';
  static const String create = '$baseUrl/create.php';
  static const String edit = '$baseUrl/edit.php';
  static const String delete = '$baseUrl/delete.php';
  static const String syncCheapShark = '$baseUrl/sync_cheapshark.php';
  static const String login = '$baseUrl/login.php';
  static const String register = '$baseUrl/register.php';
  static const String loginEmail = '$baseUrl/login_email.php';
  static const String forgotPassword = '$baseUrl/forgot_password.php';
  static const String resetPassword = '$baseUrl/reset_password.php';
  static const String verifyEmail = '$baseUrl/verify_email.php';
  static const String resendVerification = '$baseUrl/resend_verification.php';
  static const String me = '$baseUrl/me.php';
  static const String logout = '$baseUrl/logout.php';
  static const String createNotification =
      '$baseUrl/admin_create_notification.php';
  static const String myNotifications = '$baseUrl/my_notifications.php';

  /// Registrasi/pencabutan token FCM perangkat milik sesi yang login.
  static const String registerFcmToken = '$baseUrl/register_fcm_token.php';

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
