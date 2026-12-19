import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';

/// State akun. Data pengguna diambil dari [AuthService] (Firebase Auth).
/// Method login/register/updateProfile mengembalikan null bila berhasil,
/// atau pesan kesalahan, sehingga halaman tidak perlu menangani exception.
class AccountState extends ChangeNotifier {
  AccountState(this._auth);

  final AuthService _auth;
  StreamSubscription<UserProfile?>? _subscription;

  UserProfile? get currentUser => _auth.currentUser;
  bool get isLoggedIn => _auth.currentUser != null;

  /// Firebase memulihkan sesi sendiri. Di sini kita mulai mendengarkan
  /// perubahan agar widget yang memakai AccountState ikut diperbarui.
  Future<void> restoreSession() async {
    await _subscription?.cancel();
    _subscription = _auth.authStateChanges().listen((_) => notifyListeners());
  }

  Future<String?> register(UserProfile profile, String password) async {
    try {
      await _auth.register(
        name: profile.name,
        email: profile.email,
        password: password,
      );
      notifyListeners(); // nama tampilan baru saja diperbarui
      return null;
    } on AuthException catch (e) {
      return e.message;
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      await _auth.login(email, password);
      return null;
    } on AuthException catch (e) {
      return e.message;
    }
  }

  Future<String?> updateProfile({required String name}) async {
    try {
      await _auth.updateName(name);
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.message;
    }
  }

  Future<void> logout() => _auth.logout();

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}