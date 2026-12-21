
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Pesan notifikasi yang disederhanakan untuk ditampilkan di UI.
class PushMessage {
  const PushMessage({
    this.title,
    this.body,
  });

  final String? title;
  final String? body;
}

/// Antarmuka notifikasi agar mudah diganti fake saat testing.
abstract class NotificationService {
  Stream<PushMessage> get foregroundMessages;

  Stream<PushMessage> get openedMessages;

  Future<PushMessage?> initialMessage();

  Future<bool> requestPermission();

  Future<void> registerDevice(String uid);

  Future<void> subscribeReminder();

  Future<void> unsubscribeReminder();

  Future<void> stop();
}

class FcmNotificationService implements NotificationService {
  FcmNotificationService({
    FirebaseMessaging? messaging,
    FirebaseFirestore? firestore,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  static const String reminderTopic = 'pengingat-harian';

  final FirebaseMessaging _messaging;
  final FirebaseFirestore _firestore;

  StreamSubscription<String>? _registrationSub;

  static PushMessage _toPush(RemoteMessage message) {
    return PushMessage(
      title: message.notification?.title,
      body: message.notification?.body,
    );
  }

  @override
  Stream<PushMessage> get foregroundMessages =>
      FirebaseMessaging.onMessage.map(_toPush);

  @override
  Stream<PushMessage> get openedMessages =>
      FirebaseMessaging.onMessageOpenedApp.map(_toPush);

  @override
  Future<PushMessage?> initialMessage() async {
    final message = await _messaging.getInitialMessage();

    return message == null ? null : _toPush(message);
  }

  @override
  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission();

    final status = settings.authorizationStatus;

    return status == AuthorizationStatus.authorized ||
        status == AuthorizationStatus.provisional;
  }

  /// Mendaftarkan perangkat menggunakan Firebase Installation ID.
  @override
  Future<void> registerDevice(String uid) async {
    try {
      final permitted = await requestPermission();

      if (!permitted) {
        debugPrint('Izin notifikasi belum diberikan.');
        return;
      }

      // Hindari listener ganda.
      await _registrationSub?.cancel();

      // Dengarkan ID registrasi sebelum memanggil register().
      _registrationSub = _messaging.onRegistered.listen(
        (installationId) {
          _saveInstallationId(uid, installationId).catchError(
            (Object error) {
              debugPrint(
                'Gagal menyimpan Installation ID: $error',
              );
            },
          );
        },
        onError: (Object error) {
          debugPrint('Registrasi FCM gagal: $error');
        },
      );

      // Meminta Firebase mendaftarkan perangkat.
      await _messaging.register();

      debugPrint('Registrasi perangkat berhasil diminta.');
    } catch (e) {
      debugPrint('Gagal mendaftarkan perangkat: $e');
    }
  }

  /// Menyimpan Firebase Installation ID ke Firestore.
  Future<void> _saveInstallationId(
    String uid,
    String installationId,
  ) async {
    await _firestore.collection('users').doc(uid).set(
      {
        'fcmInstallationId': installationId,
        'platform': defaultTargetPlatform.name,
        'installationUpdatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    debugPrint('Installation ID berhasil disimpan.');
  }

  @override
  Future<void> subscribeReminder() async {
    await _messaging.subscribeToTopic(reminderTopic);
  }

  @override
  Future<void> unsubscribeReminder() async {
    await _messaging.unsubscribeFromTopic(reminderTopic);
  }

  @override
  Future<void> stop() async {
    await _registrationSub?.cancel();

    _registrationSub = null;
  }
}
