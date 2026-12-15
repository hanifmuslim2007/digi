import 'package:intl/intl.dart';

final DateFormat _waktuNotifikasi = DateFormat('d MMM y • HH:mm', 'id_ID');

/// Notifikasi admin yang tersimpan di backend DIGI.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.target,
    required this.createdAt,
    this.senderName = '',
  });

  final int id;
  final String title;
  final String body;
  final String target;
  final DateTime createdAt;
  final String senderName;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      target: json['target']?.toString() ?? 'all',
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      senderName: json['sender_name']?.toString() ?? '',
    );
  }

  String get waktuTampil => _waktuNotifikasi.format(createdAt);

  String get labelTarget {
    return switch (target) {
      'admin' => 'Khusus Admin',
      'user' => 'Khusus User',
      _ => 'Semua pengguna',
    };
  }
}
