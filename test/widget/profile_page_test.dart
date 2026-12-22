import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:kebiasaanku/models/user_profile.dart';
import 'package:kebiasaanku/pages/profile_page.dart';
import 'package:kebiasaanku/state/account_state.dart';
import 'package:kebiasaanku/state/habit_state.dart';

import '../helpers/fake_auth_service.dart';

void main() {
  late FakeAuthService fakeAuth;
  late AccountState account;
  late HabitState habitState;

  setUp(() {
    fakeAuth = FakeAuthService(
      initialUser: const UserProfile(
        name: 'Nabila Sakinah',
        email: 'nabila@gmail.com',
        uid: 'user-001',
      ),
    );

    account = AccountState(fakeAuth);
    habitState = HabitState();
  });

  tearDown(() async {
    account.dispose();
    habitState.dispose();
    await fakeAuth.dispose();
  });

  Widget createProfilePage() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AccountState>.value(
          value: account,
        ),
        ChangeNotifierProvider<HabitState>.value(
          value: habitState,
        ),
      ],
      child: const MaterialApp(
        home: ProfilePage(),
      ),
    );
  }

  group('ProfilePage Widget Test', () {
    // TEST 1: Nama dan email pengguna ditampilkan.
    testWidgets(
      'Menampilkan nama dan email pengguna',
      (WidgetTester tester) async {
        await tester.pumpWidget(createProfilePage());

        expect(find.text('Nabila Sakinah'), findsOneWidget);
        expect(find.text('nabila@gmail.com'), findsOneWidget);
      },
    );

    // TEST 2: Inisial pengguna ditampilkan.
    testWidgets(
      'Menampilkan inisial pengguna pada avatar',
      (WidgetTester tester) async {
        await tester.pumpWidget(createProfilePage());

        expect(find.text('N'), findsOneWidget);
        expect(find.byType(CircleAvatar), findsOneWidget);
      },
    );

    // TEST 3: Seluruh menu profil ditampilkan.
    testWidgets(
      'Menampilkan seluruh menu profil',
      (WidgetTester tester) async {
        await tester.pumpWidget(createProfilePage());

        expect(find.text('Profil'), findsOneWidget);
        expect(find.text('Pengaturan'), findsOneWidget);
        expect(find.text('Pencapaian'), findsOneWidget);
        expect(find.text('Tentang aplikasi'), findsOneWidget);
        expect(find.text('Keluar'), findsOneWidget);
      },
    );

    // TEST 4: Dialog konfirmasi logout dapat dibuka dan dibatalkan.
    testWidgets(
      'Menampilkan dialog konfirmasi keluar',
      (WidgetTester tester) async {
        await tester.pumpWidget(createProfilePage());

        await tester.tap(
          find.byKey(const Key('profile_logout')),
        );

        await tester.pumpAndSettle();

        expect(
          find.text('Keluar dari akun?'),
          findsOneWidget,
        );

        expect(
          find.text(
            'Anda perlu masuk lagi untuk melanjutkan.',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Batal'));
        await tester.pumpAndSettle();

        expect(
          find.text('Keluar dari akun?'),
          findsNothing,
        );

        expect(account.isLoggedIn, isTrue);
      },
    );
  });
}