import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

Future<void> setupMessaging({
  required void Function(RemoteMessage message) onForegroundMessage,
}) async {
  try {
    final messaging = FirebaseMessaging.instance;
    FirebaseMessaging.onMessage.listen(onForegroundMessage);

    final settings = await messaging.requestPermission();
    debugPrint('Status izin notifikasi: ${settings.authorizationStatus}');
  } catch (e) {
    debugPrint('Setup messaging gagal: $e');
  }
}

Future<String?> getDeviceToken() async {
  try {
    // ignore: deprecated_member_use
    final token = await FirebaseMessaging.instance.getToken();
    debugPrint('Device token: $token');
    return token;
  } catch (e) {
    debugPrint('Gagal mengambil token: $e');
    return null;
  }
}
