import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class PushMessage {
  const PushMessage({
    this.title,
    this.body,
  });

  final String? title;
  final String? body;
}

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

  StreamSubscription<String>? _tokenRefreshSub;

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

  @override
  Future<void> registerDevice(String uid) async {
    try {
      final permitted = await requestPermission();
      if (!permitted) {
        debugPrint('Izin notifikasi belum diberikan.');
        return;
      }

      // ignore: deprecated_member_use
      final token = await _messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await _saveToken(uid, token);
      } else {
        debugPrint('FCM token kosong saat getToken().');
      }

      await _tokenRefreshSub?.cancel();
      // ignore: deprecated_member_use
      _tokenRefreshSub = _messaging.onTokenRefresh.listen(
        (newToken) {
          _saveToken(uid, newToken).catchError(
            (Object error) => debugPrint('Gagal update token refresh: $error'),
          );
        },
        onError: (Object error) => debugPrint('onTokenRefresh error: $error'),
      );
    } catch (e) {
      debugPrint('Gagal mendaftarkan perangkat: $e');
    }
  }

  Future<void> _saveToken(String uid, String token) async {
    await _firestore.collection('users').doc(uid).set(
      {
        'fcmToken': token,
        'platform': defaultTargetPlatform.name,
        'tokenUpdatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    debugPrint('FCM token tersimpan untuk $uid.');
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
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
  }
}