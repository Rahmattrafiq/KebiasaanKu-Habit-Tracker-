import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/habit.dart';
import '../storage/local_db.dart';
import 'cloud_service.dart';

/// Menyinkronkan SQLite <-> Firestore.
/// - push: kirim baris dengan synced = 0, lalu tandai synced = 1.
/// - pull: dengarkan snapshot Firestore (realtime) dan gabungkan ke SQLite.
class SyncService {
  SyncService({
    required this._db,
    required this._cloud,
    this._onlineChanges,
    this._timeout = const Duration(seconds: 10),
  });

  final LocalDb _db;
  final CloudService _cloud;
  final Stream<bool>? _onlineChanges;
  final Duration _timeout;

  String? _uid;
  bool _pushing = false;
  StreamSubscription<void>? _habitSub;
  StreamSubscription<void>? _logSub;
  StreamSubscription<bool>? _netSub;

  /// Mulai mendengarkan cloud untuk [uid]. [onChanged] dipanggil setiap
  /// ada data yang berubah di SQLite akibat sinkronisasi.
  void start(String uid, {required Future<void> Function() onChanged}) {
    _uid = uid;

    // Kebiasaan dibaca lebih dulu; log baru dibaca setelahnya agar log
    // tidak mendahului kebiasaan induknya.
    _habitSub = _cloud.watchHabitChanges(uid).asyncMap((changes) async {
      for (final change in changes) {
        final habit = change.habit;
        if (habit == null) {
          await _db.removeRemoteHabit(change.id);
        } else {
          await _db.applyRemoteHabit(uid, habit);
        }
      }
      await onChanged();
      _startLogs(uid, onChanged);
    }).listen(
      (_) {},
      onError: (Object e) => debugPrint('Listener kebiasaan gagal: $e'),
    );

    // Kembali online -> kirim perubahan yang tertunda.
    _netSub = _onlineChanges?.listen((online) async {
      if (!online) return;
      await pushPending();
      await onChanged();
    });
  }

  void _startLogs(String uid, Future<void> Function() onChanged) {
    if (_logSub != null || _uid != uid) return;
    _logSub = _cloud.watchLogChanges(uid).asyncMap((changes) async {
      for (final change in changes) {
        if (change.isRemoved) {
          await _db.removeRemoteLog(change.id);
        } else {
          await _db.applyRemoteLog(
            uid,
            id: change.id,
            habitId: change.habitId,
            date: change.date,
            done: change.done,
          );
        }
      }
      await onChanged();
    }).listen(
      (_) {},
      onError: (Object e) => debugPrint('Listener log gagal: $e'),
    );
  }

  Future<void> stop() async {
    _uid = null;
    final subscriptions = [_habitSub, _logSub, _netSub];
    _habitSub = null;
    _logSub = null;
    _netSub = null;
    for (final subscription in subscriptions) {
      await subscription?.cancel();
    }
  }

  /// Mengirim semua perubahan lokal yang belum tersinkron.
  /// Mengembalikan true bila semuanya terkirim.
  Future<bool> pushPending() async {
    final uid = _uid;
    if (uid == null || _pushing) return false;
    _pushing = true;
    try {
      // Kebiasaan lebih dulu, baru log.
      for (final row in await _db.pendingHabits(uid)) {
        final id = row['id'] as String;
        if ((row['deleted'] as int) == 1) {
          await _cloud.deleteHabit(uid, id).timeout(_timeout);
          await _db.hardDeleteHabit(id);
        } else {
          final habit = Habit.fromMap(row);
          await _cloud.upsertHabit(uid, habit).timeout(_timeout);
          await _db.markHabitSynced(habit);
        }
      }
      for (final row in await _db.pendingLogs(uid)) {
        final done = (row['done'] as int) == 1;
        await _cloud
            .upsertLog(
              uid,
              row['habit_id'] as String,
              row['date'] as String,
              done,
            )
            .timeout(_timeout);
        await _db.markLogSynced(row['id'] as String, done);
      }
      return true;
    } on Object catch (e) {
      // Offline atau timeout: biarkan synced = 0, dicoba lagi nanti.
      debugPrint('Sinkronisasi tertunda: $e');
      return false;
    } finally {
      _pushing = false;
    }
  }
}