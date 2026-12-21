
import 'dart:async';

import 'package:kebiasaanku/models/user_profile.dart';
import 'package:kebiasaanku/services/auth_service.dart';

class FakeAuthService implements AuthService {
  UserProfile? _user;

  final StreamController<UserProfile?> _controller =
      StreamController<UserProfile?>.broadcast();

  bool failRegister = false;
  bool failLogin = false;
  bool failUpdateName = false;
  bool failUpdatePhoto = false;

  int registerCalls = 0;
  int loginCalls = 0;
  int logoutCalls = 0;
  int updateNameCalls = 0;
  int updatePhotoCalls = 0;

  String? lastEmail;
  String? lastPassword;

  FakeAuthService({UserProfile? initialUser}) {
    _user = initialUser;
  }

  @override
  UserProfile? get currentUser => _user;

  @override
  Stream<UserProfile?> authStateChanges() async* {
    yield _user;
    yield* _controller.stream;
  }

  void emitUser(UserProfile? user) {
    _user = user;
    _controller.add(user);
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    registerCalls++;

    if (failRegister) {
      throw AuthException('Registrasi gagal');
    }

    lastEmail = email;
    lastPassword = password;

    emitUser(
      UserProfile(
        name: name,
        email: email,
        uid: 'fake-uid',
      ),
    );
  }

  @override
  Future<void> login(String email, String password) async {
    loginCalls++;

    if (failLogin) {
      throw AuthException('Login gagal');
    }

    lastEmail = email;
    lastPassword = password;

    emitUser(
      UserProfile(
        name: 'Pengguna Tes',
        email: email,
        uid: 'fake-uid',
      ),
    );
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    emitUser(null);
  }

  @override
  Future<void> updateName(String name) async {
    updateNameCalls++;

    if (failUpdateName) {
      throw AuthException('Gagal mengubah nama');
    }

    final user = _user;

    if (user == null) {
      throw AuthException('Pengguna belum login');
    }

    emitUser(user.copyWith(name: name));
  }

  @override
  Future<void> updatePhotoUrl(String photoUrl) async {
    updatePhotoCalls++;

    if (failUpdatePhoto) {
      throw AuthException('Gagal mengubah foto');
    }

    final user = _user;

    if (user == null) {
      throw AuthException('Pengguna belum login');
    }

    emitUser(user.copyWith(photoUrl: photoUrl));
  }

  Future<void> dispose() async {
    await _controller.close();
  }
}
