
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/user_profile.dart';

void main() {
  group('UserProfile Unit Test', () {
    test('Membuat objek UserProfile dengan benar', () {
      const user = UserProfile(
        name: 'Nabila',
        email: 'nabila@gmail.com',
        uid: 'user-001',
      );

      expect(user.name, 'Nabila');
      expect(user.email, 'nabila@gmail.com');
      expect(user.uid, 'user-001');
    });

    test('Menghasilkan inisial nama pengguna', () {
      const user = UserProfile(
        name: 'Nabila',
        email: 'nabila@gmail.com',
      );

      expect(user.initial, 'N');
    });

    test('Menghasilkan tanda tanya jika nama kosong', () {
      const user = UserProfile(
        name: '',
        email: 'nabila@gmail.com',
      );

      expect(user.initial, '?');
    });

    test('Mengubah nama menggunakan copyWith', () {
      const user = UserProfile(
        name: 'Nabila',
        email: 'nabila@gmail.com',
      );

      final updatedUser = user.copyWith(
        name: 'Nabila Sakinah',
      );

      expect(updatedUser.name, 'Nabila Sakinah');
      expect(updatedUser.email, user.email);
    });

    test('Menyimpan dan membaca data menggunakan Map', () {
      const user = UserProfile(
        name: 'Nabila',
        email: 'nabila@gmail.com',
        uid: 'user-001',
        photoPath: '/profile/photo.jpg',
        photoUrl: 'https://example.com/photo.jpg',
      );

      final map = user.toMap();
      final result = UserProfile.fromMap(map);

      expect(result.name, user.name);
      expect(result.email, user.email);
      expect(result.uid, user.uid);
      expect(result.photoPath, user.photoPath);
      expect(result.photoUrl, user.photoUrl);
    });
  });
}
