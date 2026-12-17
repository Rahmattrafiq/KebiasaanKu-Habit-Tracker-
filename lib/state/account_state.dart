import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';

/// KERANGKA: login/registrasi hanya simulasi di memori.
/// TODO(Firebase): ganti isi method dengan AuthService + ProfileService.
/// Tanda tangan method sengaja sama dengan versi Firebase agar halaman
/// tidak perlu diubah.
class AccountState extends ChangeNotifier {
  UserProfile? _currentUser;

  UserProfile? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  Future<void> restoreSession() async {
    // TODO(Firebase): pulihkan sesi dari FirebaseAuth.currentUser.
  }

  /// Mengembalikan null bila berhasil, atau pesan kesalahan.
  Future<String?> register(UserProfile profile, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _currentUser = profile;
    notifyListeners();
    return null;
  }

  /// Mengembalikan null bila berhasil, atau pesan kesalahan.
  Future<String?> login(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final name = email.split('@').first;
    _currentUser = UserProfile(name: name, email: email);
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _currentUser = null;
    notifyListeners();
  }
}