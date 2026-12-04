import 'package:flutter/foundation.dart';

class AppConfig {
  static const apiUrl = String.fromEnvironment('API_URL');
  static const env = String.fromEnvironment('ENV');

  /// Web Push certificate key from Firebase, needed for push on the web only.
  static const fcmVapidKey = String.fromEnvironment('FCM_VAPID_KEY');

  static void assertValid() {
    if (env != 'dev' && env != 'prod') {
      throw StateError(
        "ENV must be 'dev' or 'prod'. Build with --dart-define=ENV=...",
      );
    }
    if (apiUrl.isEmpty) {
      throw StateError('API_URL not set. Build with --dart-define=API_URL=...');
    }
    if (kIsWeb && fcmVapidKey.isEmpty) {
      throw StateError(
        'FCM_VAPID_KEY not set. Build with --dart-define=FCM_VAPID_KEY=...',
      );
    }
  }

  /// GPS coordinates are rounded to this grid before sending to the server.
  /// 0.01 degrees ≈ 1km at our latitude.
  static const locationFuzzDegrees = 0.01;

  /// WhatsApp username link for contacting support.
  static const supportWhatsAppUrl = 'https://wa.me/qr/DYXM5VBMV2WQJ1';
}
