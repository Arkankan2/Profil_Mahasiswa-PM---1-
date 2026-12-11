import 'package:firebase_auth/firebase_auth.dart' as fb;

class AuthUser {
  final String uid;
  final String? email;

  const AuthUser({required this.uid, this.email});
}

class AuthService {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;

  AuthUser? get currentUser => _toAuthUser(_auth.currentUser);

  Stream<AuthUser?> get authStateChanges =>
      _auth.authStateChanges().map(_toAuthUser);

  Future<AuthUser> register(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _toAuthUser(cred.user)!;
  }

  Future<AuthUser> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _toAuthUser(cred.user)!;
  }

  Future<void> logout() => _auth.signOut();

  static AuthUser? _toAuthUser(fb.User? user) {
    return user == null ? null : AuthUser(uid: user.uid, email: user.email);
  }

  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  static String messageFor(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar';
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter)';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan, coba lagi nanti';
      case 'operation-not-allowed':
        return 'Metode Email & Kata Sandi belum diaktifkan di Firebase Console';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan';
      default:
        return e.message ?? 'Autentikasi gagal';
    }
  }
}
