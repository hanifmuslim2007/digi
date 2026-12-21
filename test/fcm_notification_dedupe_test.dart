import 'package:digi/providers/realtime_promo_provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

/// Platform palsu agar jalur show() plugin berhenti dengan aman di test:
/// implementasi Android tidak akan ditemukan, sehingga plugin tidak
/// memanggil method channel apa pun.
class _FakeLocalNotificationsPlatform
    extends FlutterLocalNotificationsPlatform {}

void main() {
  setUpAll(() {
    FlutterLocalNotificationsPlatform.instance =
        _FakeLocalNotificationsPlatform();
  });

  group('dedupe notifikasi admin (Socket.IO vs FCM)', () {
    test('ID yang sama hanya dihitung satu kali', () {
      final provider = RealtimePromoProvider()..setRole('user');

      provider.acknowledgeNotification(<String, dynamic>{
        'id': 7,
        'title': 'Flash Sale',
        'body': 'Diskon besar',
        'target': 'all',
      });
      provider.acknowledgeNotification(<String, dynamic>{
        'id': 7,
        'title': 'Flash Sale',
        'body': 'Diskon besar',
        'target': 'all',
      });
      provider.acknowledgeNotification(<String, dynamic>{
        'id': 8,
        'title': 'Pengumuman lain',
        'body': 'Isi lain',
        'target': 'all',
      });

      expect(provider.notificationCount, 2);
      expect(provider.lastNotification?['id'], 8);
    });

    test('urutan socket lalu FCM tetap dihitung satu kali', () {
      final provider = RealtimePromoProvider()..setRole('user');
      final data = <String, dynamic>{
        'id': 11,
        'title': 'Flash Sale',
        'body': 'Diskon besar',
        'target': 'user',
      };

      provider.handleNotificationReceived(data);
      provider.handleNotificationReceived(data, fromFcm: true);
      provider.handleNotificationReceived(<String, dynamic>{
        ...data,
        'id': 12,
      }, fromFcm: true);
      provider.handleNotificationReceived(<String, dynamic>{...data, 'id': 12});

      expect(provider.notificationCount, 2);
    });

    test('target admin diabaikan untuk role user', () {
      final provider = RealtimePromoProvider()..setRole('user');

      provider.acknowledgeNotification(<String, dynamic>{
        'id': 9,
        'title': 'Khusus admin',
        'body': 'Isi rahasia admin',
        'target': 'admin',
      });

      expect(provider.notificationCount, 0);
      expect(provider.lastNotification, isNull);
    });
  });
}
