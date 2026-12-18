
import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';

/// Login dan registrasi masih menggunakan simulasi memori.
/// Firebase akan diintegrasikan pada tahap berikutnya.
class AccountState extends ChangeNotifier {
  UserProfile? _currentUser;

  UserProfile? get currentUser => _currentUser;

  bool get isLoggedIn => _currentUser != null;

  Future<void> restoreSession() async {
    // TODO(Firebase): pulihkan sesi dari FirebaseAuth.
  }

  /// Registrasi pengguna
  Future<String?> register(
    UserProfile profile,
    String password,
  ) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 400),
    );

    _currentUser = profile;
    notifyListeners();

    return null;
  }

  /// Login pengguna
  Future<String?> login(
    String email,
    String password,
  ) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 400),
    );

    final name = email.split('@').first;

    _currentUser = UserProfile(
      name: name,
      email: email,
    );

    notifyListeners();

    return null;
  }

  /// Memperbarui nama profil pengguna
  void updateProfile({
    required String name,
  }) {
    if (_currentUser == null) return;

    final updatedName = name.trim();

    if (updatedName.isEmpty) return;

    _currentUser = UserProfile(
      name: updatedName,
      email: _currentUser!.email,
    );

    notifyListeners();
  }

  /// Logout pengguna
  Future<void> logout() async {
    _currentUser = null;
    notifyListeners();
  }
}
