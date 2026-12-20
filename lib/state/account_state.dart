
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';

class AccountState extends ChangeNotifier {
  AccountState(this._auth);

  final AuthService _auth;
  final ImagePicker _picker = ImagePicker();

  StreamSubscription<UserProfile?>? _subscription;

  String? _photoPath;
  bool _isRegistering = false;

  bool get isRegistering => _isRegistering;

  UserProfile? get currentUser {
    if (_isRegistering) return null;

    final user = _auth.currentUser;

    if (user == null) return null;

    return user.copyWith(photoPath: _photoPath);
  }

  bool get isLoggedIn =>
      !_isRegistering && _auth.currentUser != null;

  String get _photoKey {
    final user = _auth.currentUser;
    return 'profile_photo_${user?.uid ?? user?.email ?? 'guest'}';
  }

  Future<void> _loadPhoto() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString(_photoKey);

    if (path != null && await File(path).exists()) {
      _photoPath = path;
    } else {
      _photoPath = null;
      await prefs.remove(_photoKey);
    }

    notifyListeners();
  }

  Future<void> restoreSession() async {
    await _subscription?.cancel();

    _subscription = _auth.authStateChanges().listen((user) async {
      if (_isRegistering) return;

      _photoPath = null;

      if (user != null) {
        await _loadPhoto();
      } else {
        notifyListeners();
      }
    });

    if (_auth.currentUser != null && !_isRegistering) {
      await _loadPhoto();
    }
  }

  // REGISTRASI TANPA LANGSUNG MASUK DASHBOARD
  Future<String?> register(
    UserProfile profile,
    String password,
  ) async {
    if (_isRegistering) {
      return 'Registrasi sedang diproses.';
    }

    _isRegistering = true;
    notifyListeners();

    try {
      await _auth.register(
        name: profile.name,
        email: profile.email,
        password: password,
      );

      // Firebase otomatis login setelah registrasi.
      // Keluarkan sesi agar pengguna harus login manual.
      await _auth.logout();

      _photoPath = null;

      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Gagal melakukan registrasi: $e';
    } finally {
      _isRegistering = false;
      notifyListeners();
    }
  }

  // LOGIN
  Future<String?> login(
    String email,
    String password,
  ) async {
    try {
      await _auth.login(email, password);
      await _loadPhoto();

      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Gagal masuk: $e';
    }
  }

  // UPDATE NAMA PROFIL
  Future<String?> updateProfile({
    required String name,
  }) async {
    try {
      await _auth.updateName(name);
      notifyListeners();

      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Gagal memperbarui profil: $e';
    }
  }

  // GANTI FOTO PROFIL
  Future<String?> updateProfilePhoto() async {
    try {
      final user = _auth.currentUser;

      if (user == null) {
        return 'Pengguna tidak ditemukan';
      }

      final XFile? selected = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1000,
      );

      if (selected == null) return null;

      final directory =
          await getApplicationDocumentsDirectory();

      final extension =
          selected.path.split('.').last.toLowerCase();

      final destination =
          '${directory.path}/profile_${user.uid}.$extension';

      final oldPath = _photoPath;

      final savedFile = await File(selected.path).copy(
        destination,
      );

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        _photoKey,
        savedFile.path,
      );

      _photoPath = savedFile.path;
      notifyListeners();

      if (oldPath != null && oldPath != savedFile.path) {
        final oldFile = File(oldPath);

        if (await oldFile.exists()) {
          await oldFile.delete();
        }
      }

      return null;
    } catch (e) {
      return 'Gagal mengganti foto profil: $e';
    }
  }

  // HAPUS FOTO PROFIL
  Future<String?> removeProfilePhoto() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final oldPath = _photoPath;

      await prefs.remove(_photoKey);

      _photoPath = null;
      notifyListeners();

      if (oldPath != null) {
        final file = File(oldPath);

        if (await file.exists()) {
          await file.delete();
        }
      }

      return null;
    } catch (e) {
      return 'Gagal menghapus foto profil: $e';
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await _auth.logout();

    _photoPath = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
