import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Pesan notifikasi yang disederhanakan untuk ditampilkan di UI.
class PushMessage {
  const PushMessage({this.title, this.body});

  final String? title;
  final String? body;
}

/// Antarmuka notifikasi. Dibuat abstrak agar mudah diganti fake saat test.
abstract class NotificationService {
  /// Pesan yang diterima saat aplikasi sedang dibuka (foreground).
  Stream<PushMessage> get foregroundMessages;

  /// Pesan yang diketuk pengguna saat aplikasi di background.
  Stream<PushMessage> get openedMessages;

  /// Pesan yang diketuk pengguna saat aplikasi sebelumnya terminated.
  Future<PushMessage?> initialMessage();

  Future<bool> requestPermission();

  /// Meminta izin, mengambil token, dan menyimpannya ke Firestore.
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
  StreamSubscription<String>? _tokenSub;

  static PushMessage _toPush(RemoteMessage message) => PushMessage(
        title: message.notification?.title,
        body: message.notification?.body,
      );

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
    await requestPermission();
    final token = await _messaging.getToken();
    if (token != null) await _saveToken(uid, token);

    await _tokenSub?.cancel();
    _tokenSub = _messaging.onTokenRefresh.listen((newToken) {
      _saveToken(uid, newToken).catchError((Object e) {
        debugPrint('Gagal menyimpan token baru: $e');
      });
    });
  }

  Future<void> _saveToken(String uid, String token) {
    return _firestore.collection('users').doc(uid).set({
      'fcmToken': token,
      'platform': 'android',
      'tokenUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> subscribeReminder() =>
      _messaging.subscribeToTopic(reminderTopic);

  @override
  Future<void> unsubscribeReminder() =>
      _messaging.unsubscribeFromTopic(reminderTopic);

  @override
  Future<void> stop() async {
    await _tokenSub?.cancel();
    _tokenSub = null;
  }
}