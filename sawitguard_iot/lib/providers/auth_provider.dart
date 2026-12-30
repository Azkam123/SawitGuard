// lib/providers/auth_provider.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/services/supabase_otp_service.dart';
import '../data/services/firebase_auth_service.dart';
import '../data/services/fcm_service.dart';
import '../data/models/user_model.dart';

enum AuthStatus { initial, authenticated, unauthenticated, loading }

class AuthProvider extends ChangeNotifier {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final SupabaseOtpService _otpService = SupabaseOtpService();
  final FcmService _fcmService = FcmService();
  StreamSubscription<String>? _tokenSubscription;

  AuthStatus _status = AuthStatus.initial;
  UserModel? _userModel;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get userModel => _userModel;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _status == AuthStatus.authenticated;

  AuthProvider() {
    _authService.authStateChanges.listen(_onAuthChanged);
  }

  Future<void> _onAuthChanged(User? user) async {
    if (user == null) {
      _status = AuthStatus.unauthenticated;
      _userModel = null;
      _tokenSubscription?.cancel();
      _tokenSubscription = null;
    } else {
      _status = AuthStatus.authenticated;
      _registerPush();
      // Ambil profil di latar belakang secara asinkron (tidak memblokir UI)
      _authService.getUserProfile(user.uid).then((prof) {
        if (prof != null) {
          _userModel = prof;
          notifyListeners();
        }
      });
    }
    notifyListeners();
  }

  User? get currentUser => _authService.currentUser;
  bool get isEmailVerified => _authService.currentUser?.emailVerified ?? false;

  Future<bool> signIn(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      debugPrint('[AuthProvider] Mengirim kredensial login ke FirebaseAuth...');
      final cred = await _authService
          .signIn(email.trim(), password)
          .timeout(const Duration(seconds: 8));

      debugPrint('[AuthProvider] Login FirebaseAuth berhasil: ${cred.user?.email}');
      _status = AuthStatus.authenticated;
      notifyListeners();

      // Ambil profil di latar belakang tanpa menahan navigasi
      final uid = cred.user?.uid;
      if (uid != null) {
        _authService.getUserProfile(uid).then((prof) {
          if (prof != null) {
            _userModel = prof;
            notifyListeners();
          }
        });
      }
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('[AuthProvider] FirebaseAuthException: ${e.code} - ${e.message}');
      _errorMessage = _mapAuthError(e.code);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('[AuthProvider] signIn general error: $e');
      _errorMessage = 'Gagal masuk: Periksa koneksi internet Anda atau coba lagi ($e).';
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  /// Request and send 6-digit OTP code to Gmail
  Future<String?> requestOtp(String email) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final otp = await _otpService.sendOtpToEmail(email);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return otp;
    } catch (e) {
      _errorMessage = 'Gagal mengirim kode OTP: $e';
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return null;
    }
  }

  /// Ambil OTP aktif terakhir untuk email tertentu
  Future<String?> getLatestActiveOtp(String email) async {
    return await _otpService.getLatestActiveOtp(email);
  }

  /// Verify entered OTP and finalize account registration
  Future<bool> verifyOtpAndRegister({
    required String email,
    required String enteredOtp,
    required String password,
    required String nama,
    required String noHp,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final isValid = await _otpService.verifyOtp(
        email: email,
        enteredOtp: enteredOtp,
      );

      if (!isValid) {
        _errorMessage = 'Kode OTP salah atau telah kedaluwarsa.';
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return false;
      }

      // OTP Valid -> Daftarkan ke Firebase Auth & RTDB
      await _authService.signUp(
        email: email,
        password: password,
        nama: nama,
        noHp: noHp,
      );

      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e.code);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Pendaftaran gagal: $e';
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String nama,
    required String noHp,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.signUp(
        email: email,
        password: password,
        nama: nama,
        noHp: noHp,
      );
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e.code);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal mendaftar: $e';
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> checkEmailVerified() async {
    return await _authService.checkEmailVerified();
  }

  Future<void> resendVerificationEmail() async {
    await _authService.sendVerificationEmail();
  }

  Future<void> signOut() async {
    // Hapus token selagi masih login, agar HP ini tidak lagi menerima alarm.
    final uid = _authService.currentUser?.uid;
    if (uid != null) {
      try {
        await _tokenSubscription?.cancel();
        _tokenSubscription = null;
        await _authService
            .removeFcmToken(uid)
            .timeout(const Duration(seconds: 3));
      } catch (e) {
        debugPrint('[AuthProvider] Gagal menghapus token FCM: $e');
      }
    }
    await _authService.signOut();
  }

  /// Ubah nama pemilik kebun
  Future<void> updateName(String nama) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;
    await _authService.updateName(uid, nama);
    final profile = await _authService.getUserProfile(uid);
    if (profile != null) {
      _userModel = profile;
      notifyListeners();
    }
  }

  /// Daftarkan HP ini sebagai penerima notifikasi intrusi
  Future<void> _registerPush() async {
    try {
      await _fcmService.requestPermission();
      await _tokenSubscription?.cancel();
      _tokenSubscription = _fcmService.onTokenRefresh.listen(
        (token) => saveFcmToken(token).catchError((e) {
          debugPrint('[AuthProvider] Gagal menyimpan token FCM: $e');
        }),
      );
      final token = await _fcmService.getToken();
      if (token != null) await saveFcmToken(token);
    } catch (e) {
      debugPrint('[AuthProvider] Registrasi FCM gagal: $e');
    }
  }

  Future<void> saveFcmToken(String token) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;
    await _authService.saveFcmToken(uid, token);
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Email tidak terdaftar.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan login.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah. Periksa jaringan Anda.';
      default:
        return 'Terjadi kesalahan ($code). Silakan coba lagi.';
    }
  }
}
