// lib/data/services/fcm_service.dart
import 'package:firebase_messaging/firebase_messaging.dart';

/// Registrasi FCM. Tampilan notifikasi ditangani Android:
/// - aplikasi di latar belakang / tertutup: sistem menampilkan payload
///   `notification` dari Cloud Functions pada channel darurat;
/// - aplikasi terbuka: SawitGuardService sudah membunyikan alarm sendiri.
/// Karena itu tidak perlu handler pesan di Dart.
class FcmService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  /// Minta izin notifikasi (wajib di Android 13+)
  Future<void> requestPermission() async {
    await _fcm.requestPermission(alert: true, badge: true, sound: true);
  }

  /// Token FCM perangkat ini
  Future<String?> getToken() => _fcm.getToken();

  /// Token bisa berganti sewaktu-waktu
  Stream<String> get onTokenRefresh => _fcm.onTokenRefresh;
}
