import 'package:intl/intl.dart';

final DateFormat _waktuTampil = DateFormat('d MMM y • HH:mm', 'id_ID');

/// Satu pengumuman flash sale yang diterima lewat Socket.IO.
///
/// Bentuk payload mengikuti kontrak event `promo:received`:
/// `{gameTitle, discount, store, timestamp}`.
class PromoAnnouncement {
  const PromoAnnouncement({
    required this.gameTitle,
    required this.discount,
    required this.store,
    required this.timestamp,
  });

  final String gameTitle;
  final int discount;
  final String store;
  final DateTime timestamp;

  factory PromoAnnouncement.fromJson(Map<String, dynamic> json) {
    return PromoAnnouncement(
      gameTitle: json['gameTitle']?.toString() ?? '',
      discount: int.tryParse(json['discount']?.toString() ?? '') ?? 0,
      store: json['store']?.toString() ?? '',
      timestamp:
          DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gameTitle': gameTitle,
      'discount': discount,
      'store': store,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  String get labelDiskon => '−$discount%';

  String get waktuTampil => _waktuTampil.format(timestamp);
}
