import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import '../messaging/messaging_service.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';

class AccountState extends ChangeNotifier {
  AccountState({
    AuthService? auth,
    ProfileService? profiles,
    Future<String?> Function()? tokenProvider,
  })  : _auth = auth ?? AuthService(),
        _profiles = profiles ?? ProfileService(),
        _tokenProvider = tokenProvider ?? getDeviceToken;

  final AuthService _auth;
  final ProfileService _profiles;
  final Future<String?> Function() _tokenProvider;

  final List<String> _activities = [];
  User? _currentUser;
  User? _pendingProfile;
  bool _busyAuth = false;
  StreamSubscription<User?>? _profileSub;
  StreamSubscription<AuthUser?>? _authSub;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  List<String> get activities => List.unmodifiable(_activities);

  /// Dipanggil sebelum runApp() agar sesi Firebase yang masih aktif
  /// langsung memiliki data profil.
  Future<void> restoreSession() async {
    _startAuthListener();
    final authUser = _auth.currentUser;
    if (authUser == null) return;
    _currentUser = await _loadProfile(authUser);
    _watchProfile(authUser.uid);
    _saveDeviceToken(authUser.uid);
  }

  void _startAuthListener() {
    _authSub?.cancel();
    _authSub = _auth.authStateChanges.listen((authUser) async {
      if (_busyAuth) return;
      if (authUser == null) {
        if (_currentUser != null) {
          unawaited(_profileSub?.cancel());
          _profileSub = null;
          _currentUser = null;
          notifyListeners();
        }
        return;
      }
      if (_currentUser != null) return;

      final pending = _pendingProfile;
      if (pending != null && pending.email == authUser.email) {
        _pendingProfile = null;
        _currentUser = pending;
        _addActivity('Registrasi akun baru (${pending.email})');
        notifyListeners();
        unawaited(_profiles.save(authUser.uid, pending).catchError((Object e) {
          debugPrint('Gagal sinkronisasi profil tertunda: $e');
        }));
      } else {
        _currentUser = await _loadProfile(authUser);
        _addActivity('Login berhasil (${authUser.email ?? '-'})');
        notifyListeners();
      }
      _watchProfile(authUser.uid);
      _saveDeviceToken(authUser.uid);
    });
  }

  void _watchProfile(String uid) {
    _profileSub?.cancel();
    _profileSub = _profiles.watch(uid).listen(
      (profile) {
        if (profile == null) return;
        _currentUser = profile;
        notifyListeners();
      },
      onError: (Object e) => debugPrint('Gagal memantau profil: $e'),
    );
  }

  Future<User> _loadProfile(AuthUser authUser) async {
    try {
      final profile = await _profiles
          .get(authUser.uid)
          .timeout(const Duration(seconds: 5));
      if (profile != null) return profile;
    } catch (e) {
      debugPrint('Gagal memuat profil dari Firestore: $e');
    }
    final email = authUser.email ?? '-';
    return User(name: email, nim: '-', email: email, age: 0, role: 'Mahasiswa');
  }

  Future<void> _saveDeviceToken(String uid) async {
    final token = await _tokenProvider();
    if (token == null) return;
    try {
      await _profiles.update(uid, {'fcmToken': token});
    } catch (_) {}
  }

  Future<String?> register(User profile, String password) async {
    AuthUser? authUser;
    _busyAuth = true;
    _pendingProfile = profile;
    try {
      authUser = await _auth
          .register(profile.email, password)
          .timeout(const Duration(seconds: 25));
      try {
        await _profiles
            .save(authUser.uid, profile)
            .timeout(const Duration(seconds: 5));
      } on TimeoutException {
        debugPrint(
          'Simpan profil ke Firestore timeout, dilanjutkan dengan data lokal',
        );
      }
      _pendingProfile = null;
      _currentUser = profile;
      _addActivity('Registrasi akun baru (${profile.email})');
      notifyListeners();
      _watchProfile(authUser.uid);
      _saveDeviceToken(authUser.uid);
      return null;
    } on TimeoutException {
      return 'Koneksi ke server autentikasi habis waktu. Jika Wi-Fi bermasalah (IPv6), coba ganti ke data seluler.';
    } on fb.FirebaseAuthException catch (e) {
      _pendingProfile = null;
      return AuthService.messageFor(e);
    } on fb.FirebaseException catch (e) {
      _pendingProfile = null;
      if (authUser != null) {
        try {
          await _auth.logout();
        } catch (_) {}
      }
      return 'Gagal menyimpan profil (${e.code}): ${e.message ?? 'Periksa konfigurasi Firestore'}';
    } catch (e) {
      _pendingProfile = null;
      if (authUser != null) {
        await _auth.logout();
      }
      return 'Terjadi kesalahan: $e';
    } finally {
      _busyAuth = false;
    }
  }

  Future<String?> login(String email, String password) async {
    _busyAuth = true;
    _pendingProfile = null;
    try {
      final authUser = await _auth
          .login(email, password)
          .timeout(const Duration(seconds: 25));
      _currentUser = await _loadProfile(authUser);
      _addActivity('Login berhasil ($email)');
      notifyListeners();
      _watchProfile(authUser.uid);
      _saveDeviceToken(authUser.uid);
      return null;
    } on TimeoutException {
      return 'Koneksi ke server autentikasi habis waktu. Jika Wi-Fi bermasalah (IPv6), coba ganti ke data seluler.';
    } on fb.FirebaseAuthException catch (e) {
      return AuthService.messageFor(e);
    } catch (e) {
      return 'Terjadi kesalahan: $e';
    } finally {
      _busyAuth = false;
    }
  }

  Future<void> logout() async {
    final email = _currentUser?.email;
    _pendingProfile = null;
    unawaited(_profileSub?.cancel());
    _profileSub = null;
    await _auth.logout();
    _addActivity('Logout ($email)');
    _currentUser = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }

  void updateProfile({required String name, required int age}) {
    assert(name.trim().isNotEmpty, 'Nama tidak boleh kosong');
    final current = _currentUser;
    final uid = _auth.currentUser?.uid;
    if (current == null || uid == null) return;

    _currentUser = current.copyWith(name: name, age: age);
    _addActivity('Profil diperbarui');
    notifyListeners();

    _profiles.update(uid, {'name': name, 'age': age}).catchError(
          (Object e) => debugPrint('Gagal menyimpan profil: $e'),
        );
  }

  void recordActivity(String message) {
    _addActivity(message);
    notifyListeners();
  }

  void _addActivity(String message) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    _activities.insert(0, '[$hh:$mm] $message');
    if (_activities.length > 20) _activities.removeLast();
  }
}
