import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth_gate.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/cloud_service.dart';
import 'services/notification_service.dart';
import 'services/quote_service.dart';
import 'services/sync_service.dart';
import 'state/account_state.dart';
import 'state/habit_state.dart';
import 'state/quote_state.dart';
import 'state/reminder_state.dart';
import 'state/theme_state.dart';
import 'storage/local_db.dart';
import 'storage/settings_storage.dart';
import 'utils/app_theme.dart';

final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Dijalankan Android saat pesan datang ketika aplikasi di background.
/// Harus berupa fungsi top-level.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('Pesan di background: ${message.messageId}');
}

void _showPush(PushMessage message, {String prefix = ''}) {
  final text = [message.title, message.body].whereType<String>().join(': ');
  messengerKey.currentState?.showSnackBar(
    SnackBar(
      content: Text('$prefix$text'),
      duration: const Duration(seconds: 6),
    ),
  );
}

Future<void> _onUserChanged(NotificationService service, String? uid) async {
  try {
    if (uid == null) {
      await service.stop();
    } else {
      await service.registerDevice(uid);
    }
  } on Object catch (e) {
    debugPrint('Notifikasi: $e');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  debugPrint('Firebase terhubung ke: ${Firebase.app().options.projectId}');

  final settings = SettingsStorage();
  final AuthService authService = FirebaseAuthService();
  final CloudService cloud = FirestoreCloudService();
  final NotificationService notifications = FcmNotificationService();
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
  final reminder = ReminderState(service: notifications, storage: settings);

  await Future.wait([
    account.restoreSession(),
    theme.load(),
    reminder.load(),
    habits.bindUser(authService.currentUser?.uid),
  ]);

  // Data dan token notifikasi mengikuti akun yang sedang masuk.
  authService.authStateChanges().listen((user) {
    habits.bindUser(user?.uid);
    unawaited(_onUserChanged(notifications, user?.uid));
  });

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>.value(value: authService),
        Provider<CloudService>.value(value: cloud),
        ChangeNotifierProvider.value(value: account),
        ChangeNotifierProvider.value(value: habits),
        ChangeNotifierProvider.value(value: quote),
        ChangeNotifierProvider.value(value: theme),
        ChangeNotifierProvider.value(value: reminder),
      ],
      child: const KebiasaanKuApp(),
    ),
  );

  // Kondisi FOREGROUND: pesan masuk saat aplikasi terbuka.
  //notifications.foregroundMessages.listen(_showPush);
  notifications.openedMessages.listen(
    (message) {if (reminder.enabled) _showPush(message);
    });
  // Kondisi BACKGROUND: notifikasi diketuk, aplikasi kembali ke depan.
  notifications.openedMessages.listen(
    (message) => _showPush(message, prefix: 'Dibuka dari notifikasi: '),
  );
  // Kondisi TERMINATED: notifikasi diketuk saat aplikasi sebelumnya mati.
  unawaited(
    notifications.initialMessage().then((message) {
      if (message == null) return;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _showPush(message, prefix: 'Dibuka dari notifikasi: '),
      );
    }),
  );
}

class KebiasaanKuApp extends StatelessWidget {
  const KebiasaanKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<ThemeState, ThemeMode>((s) => s.mode);

    return MaterialApp(
      scaffoldMessengerKey: messengerKey,
      debugShowCheckedModeBanner: false,
      title: 'KebiasaanKu',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const AuthGate(),
    );
  }
}