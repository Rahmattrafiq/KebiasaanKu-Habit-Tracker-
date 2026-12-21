
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/user_profile.dart';
import 'package:kebiasaanku/state/account_state.dart';

import '../helpers/fake_auth_service.dart';

void main() {
  late FakeAuthService fakeAuth;
  late AccountState account;

  setUp(() {
    fakeAuth = FakeAuthService();
    account = AccountState(fakeAuth);
  });

  tearDown(() async {
    account.dispose();
    await fakeAuth.dispose();
  });

  group('AccountState Unit Test', () {
    test('Pengguna belum login saat aplikasi dimulai', () {
      expect(account.currentUser, isNull);
      expect(account.isLoggedIn, false);
    });

    test('Registrasi berhasil dan tidak langsung login', () async {
      const profile = UserProfile(
        name: 'Nabila',
        email: 'nabila@gmail.com',
      );

      final error = await account.register(
        profile,
        'password123',
      );

      expect(error, isNull);
      expect(fakeAuth.registerCalls, 1);
      expect(fakeAuth.logoutCalls, 1);
      expect(account.currentUser, isNull);
      expect(account.isLoggedIn, false);
      expect(account.isRegistering, false);
    });

    test('Registrasi gagal menampilkan pesan kesalahan', () async {
      fakeAuth.failRegister = true;

      const profile = UserProfile(
        name: 'Nabila',
        email: 'nabila@gmail.com',
      );

      final error = await account.register(
        profile,
        'password123',
      );

      expect(error, 'Registrasi gagal');
      expect(account.isRegistering, false);
      expect(account.isLoggedIn, false);
    });

    test('Login gagal jika autentikasi ditolak', () async {
      fakeAuth.failLogin = true;

      final error = await account.login(
        'nabila@gmail.com',
        'password123',
      );

      expect(error, 'Login gagal');
      expect(account.isLoggedIn, false);
    });

    test('Mengubah nama profil berhasil', () async {
      fakeAuth.emitUser(
        const UserProfile(
          name: 'Nabila',
          email: 'nabila@gmail.com',
          uid: 'user-001',
        ),
      );

      final error = await account.updateProfile(
        name: 'Nabila Sakinah',
      );

      expect(error, isNull);
      expect(fakeAuth.currentUser?.name, 'Nabila Sakinah');
      expect(fakeAuth.updateNameCalls, 1);
    });

    test('Mengubah nama profil gagal', () async {
      fakeAuth.emitUser(
        const UserProfile(
          name: 'Nabila',
          email: 'nabila@gmail.com',
          uid: 'user-001',
        ),
      );

      fakeAuth.failUpdateName = true;

      final error = await account.updateProfile(
        name: 'Nama Baru',
      );

      expect(error, 'Gagal mengubah nama');
      expect(fakeAuth.currentUser?.name, 'Nabila');
    });

    test('Logout berhasil menghapus sesi pengguna', () async {
      fakeAuth.emitUser(
        const UserProfile(
          name: 'Nabila',
          email: 'nabila@gmail.com',
          uid: 'user-001',
        ),
      );

      expect(account.isLoggedIn, true);

      await account.logout();

      expect(account.isLoggedIn, false);
      expect(account.currentUser, isNull);
      expect(fakeAuth.logoutCalls, 1);
    });
  });
}
