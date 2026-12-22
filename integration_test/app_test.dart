
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'package:kebiasaanku/models/quote.dart';
import 'package:kebiasaanku/models/user_profile.dart';
import 'package:kebiasaanku/pages/main_shell.dart';
import 'package:kebiasaanku/services/quote_service.dart';
import 'package:kebiasaanku/state/account_state.dart';
import 'package:kebiasaanku/state/habit_state.dart';
import 'package:kebiasaanku/state/quote_state.dart';
import 'package:kebiasaanku/storage/settings_storage.dart';

import '../test/helpers/fake_auth_service.dart';

// Storage palsu agar tidak menggunakan SharedPreferences asli.
class FakeSettingsStorage extends SettingsStorage {
  Quote? savedQuote;

  @override
  Future<void> setLastQuote(Quote quote) async {
    savedQuote = quote;
  }

  @override
  Future<Quote?> getLastQuote() async {
    return savedQuote;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late FakeAuthService fakeAuth;
  late AccountState account;
  late HabitState habits;
  late QuoteState quote;
  late MockClient mockClient;

  setUp(() {
    fakeAuth = FakeAuthService(
      initialUser: const UserProfile(
        name: 'Nabila Sakinah',
        email: 'nabila@gmail.com',
        uid: 'user-001',
      ),
    );

    account = AccountState(fakeAuth);
    habits = HabitState();

    // Server tiruan agar tidak membutuhkan internet.
    mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'id': 1,
          'quote': 'Kebiasaan kecil membawa perubahan besar.',
          'author': 'Pengujian KebiasaanKu',
        }),
        200,
        headers: {
          'content-type': 'application/json',
        },
      );
    });

    quote = QuoteState(
      service: QuoteService(client: mockClient),
      storage: FakeSettingsStorage(),
    );
  });

  tearDown(() async {
    account.dispose();
    habits.dispose();
    quote.dispose();
    mockClient.close();
    await fakeAuth.dispose();
  });

  Widget createTestApp() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AccountState>.value(
          value: account,
        ),
        ChangeNotifierProvider<HabitState>.value(
          value: habits,
        ),
        ChangeNotifierProvider<QuoteState>.value(
          value: quote,
        ),
      ],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: MainShell(),
      ),
    );
  }

  group('KebiasaanKu Integration Test', () {
    testWidgets(
      'Pengguna dapat membuka aplikasi dan berpindah halaman',
      (WidgetTester tester) async {
        // 1. Membuka aplikasi.
        await tester.pumpWidget(createTestApp());
        await tester.pump(const Duration(seconds: 2));

        // 2. Memastikan nama pengguna muncul di Beranda.
        expect(
          find.text('Halo, Nabila Sakinah'),
          findsOneWidget,
        );

        // 3. Memastikan halaman Beranda berhasil dibuka.
        expect(
          find.text('Progres hari ini'),
          findsOneWidget,
        );

        // 4. Berpindah ke halaman Kebiasaan.
        await tester.tap(
          find.byIcon(Icons.checklist_outlined),
        );
        await tester.pump(const Duration(milliseconds: 500));

        expect(
          find.text('Kebiasaan'),
          findsAtLeastNWidgets(1),
        );

        expect(
          find.text('0 kebiasaan aktif'),
          findsOneWidget,
        );

        // 5. Berpindah ke halaman Statistik.
        await tester.tap(
          find.byIcon(Icons.bar_chart_outlined),
        );
        await tester.pump(const Duration(milliseconds: 500));

        expect(
          find.text('Ringkasan minggu ini'),
          findsOneWidget,
        );

        // 6. Berpindah ke halaman Profil.
        await tester.tap(
          find.byIcon(Icons.person_outline_rounded),
        );
        await tester.pump(const Duration(milliseconds: 500));

        expect(
          find.text('Informasi Akun'),
          findsOneWidget,
        );

        expect(
          find.text('Nabila Sakinah'),
          findsAtLeastNWidgets(1),
        );

        // 7. Kembali ke halaman Beranda.
        await tester.tap(
          find.byIcon(Icons.today_outlined),
        );
        await tester.pump(const Duration(milliseconds: 500));

        expect(
          find.text('Halo, Nabila Sakinah'),
          findsOneWidget,
        );
      },
    );
  });
}
