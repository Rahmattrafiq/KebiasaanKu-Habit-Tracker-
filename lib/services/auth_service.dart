import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';

class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class AuthService {
  UserProfile? get currentUser;

  Stream<UserProfile?> authStateChanges();

  Future<void> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> login(
    String email,
    String password,
  );

  Future<void> logout();

  Future<void> updateName(String name);

  Future<void> updatePhotoUrl(String photoUrl);
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  static UserProfile? _toProfile(User? user) {
    if (user == null) return null;

    final email = user.email ?? '';

    final displayName =
        user.displayName?.trim() ?? '';

    final name = displayName.isNotEmpty
        ? displayName
        : email.split('@').first;

    return UserProfile(
      name: name,
      email: email,
      uid: user.uid,
      photoUrl: user.photoURL,
    );
  }

  @override
  UserProfile? get currentUser =>
      _toProfile(_auth.currentUser);

  @override
  Stream<UserProfile?> authStateChanges() =>
      _auth.authStateChanges().map(_toProfile);

  // Registrasi akun baru.
  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    bool accountCreated = false;

    try {
      final credential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      accountCreated = true;

      await credential.user?.updateDisplayName(name);

      await credential.user?.reload();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e));
    } finally {
      // Akhiri sesi otomatis setelah registrasi.
      if (accountCreated) {
        await _auth.signOut();
      }
    }
  }

  // Login menggunakan email dan kata sandi.
  @override
  Future<void> login(
    String email,
    String password,
  ) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e));
    }
  }

  // Logout.
  @override
  Future<void> logout() => _auth.signOut();

  // Mengubah nama pengguna.
  @override
  Future<void> updateName(String name) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw AuthException(
        'Sesi berakhir. Silakan masuk lagi.',
      );
    }

    try {
      await user.updateDisplayName(name);

      await user.reload();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e));
    }
  }

  // Mengubah URL foto profil.
  @override
  Future<void> updatePhotoUrl(String photoUrl) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw AuthException(
        'Sesi berakhir. Silakan masuk lagi.',
      );
    }

    try {
      await user.updatePhotoURL(photoUrl);

      await user.reload();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e));
    }
  }

  // Pesan kesalahan autentikasi.
  static String _message(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';

      case 'user-disabled':
        return 'Akun ini dinonaktifkan.';

      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';

      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';

      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';

      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';

      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';

      case 'operation-not-allowed':
        return 'Login email/kata sandi belum diaktifkan di Firebase Console.';

      default:
        return 'Terjadi kesalahan (${e.code}).';
    }
  }
}
