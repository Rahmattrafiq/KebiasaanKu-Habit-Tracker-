import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth_gate.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/cloud_service.dart';
import 'services/quote_service.dart';
import 'services/sync_service.dart';
import 'state/account_state.dart';
import 'state/habit_state.dart';
import 'state/quote_state.dart';
import 'state/theme_state.dart';
import 'storage/local_db.dart';
import 'storage/settings_storage.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('Firebase terhubung ke: ${Firebase.app().options.projectId}');

  final settings = SettingsStorage();
  final AuthService authService = FirebaseAuthService();
  final CloudService cloud = FirestoreCloudService();
  final localDb = LocalDb();
  final sync = SyncService(
    db: localDb,
    cloud: cloud,
    onlineChanges: Connectivity().onConnectivityChanged.map(
          (results) => results.any((r) => r != ConnectivityResult.none),
        ),
  );

  final account = AccountState(authService);
  final habits = HabitState(db: localDb, sync: sync);
  final quote = QuoteState(service: QuoteService(), storage: settings);
  final theme = ThemeState(settings);

  await Future.wait([
    account.restoreSession(),
    theme.load(),
    habits.bindUser(authService.currentUser?.uid),
  ]);

  // Data kebiasaan mengikuti akun: masuk -> muat data akun itu, keluar -> kosongkan.
  authService.authStateChanges().listen((user) => habits.bindUser(user?.uid));

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>.value(value: authService),
        Provider<CloudService>.value(value: cloud),
        ChangeNotifierProvider.value(value: account),
        ChangeNotifierProvider.value(value: habits),
        ChangeNotifierProvider.value(value: quote),
        ChangeNotifierProvider.value(value: theme),
      ],
      child: const KebiasaanKuApp(),
    ),
  );
}

class KebiasaanKuApp extends StatelessWidget {
  const KebiasaanKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<ThemeState, ThemeMode>((s) => s.mode);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KebiasaanKu',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const AuthGate(),
    );
  }
}