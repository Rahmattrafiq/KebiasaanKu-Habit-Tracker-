import 'package:flutter/foundation.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../services/sync_service.dart';
import '../storage/local_db.dart';
import '../utils/date_helper.dart';
import '../utils/habit_stats.dart';

/// State kebiasaan milik pengguna yang sedang masuk.
/// Data di memori dipakai UI, ditulis ke SQLite (per user_id), lalu
/// disinkronkan ke Firestore oleh [SyncService].
class HabitState extends ChangeNotifier {
  HabitState({DateTime Function()? clock, this._db, this._sync})
      : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final LocalDb? _db; // null = hanya memori (berguna untuk unit test)
  final SyncService? _sync;
  final List<Habit> _habits = [];
  final Map<String, Set<String>> _doneDates = {};
  String? _uid;
  int _pending = 0;
  int _nextId = 1;

  DateTime get today => dateOnly(_clock());
  List<Habit> get habits => List.unmodifiable(_habits);
  int get totalCount => _habits.length;
  int get doneTodayCount => _habits.where((h) => isDoneToday(h.id)).length;

  /// Jumlah perubahan lokal yang belum terkirim ke cloud.
  int get pendingCount => _pending;

  /// Dipanggil saat pengguna masuk (uid) atau keluar (null).
  Future<void> bindUser(String? uid) async {
    if (uid == _uid) return;
    _uid = uid;
    await _sync?.stop();
    _habits.clear();
    _doneDates.clear();
    _pending = 0;

    final db = _db;
    if (uid == null || db == null) {
      notifyListeners();
      return;
    }
    await _reload();
    _sync?.start(uid, onChanged: _reload);
    _sync?.pushPending().then((_) => _refreshPending());
  }

  Future<void> _reload() async {
    final db = _db;
    final uid = _uid;
    if (db == null || uid == null) return;
    final habits = await db.getHabits(uid);
    final done = await db.getDoneDates(uid);
    final pending = await db.pendingCount(uid);
    if (uid != _uid) return; // pengguna berganti selama menunggu
    _habits
      ..clear()
      ..addAll(habits);
    _doneDates
      ..clear()
      ..addAll(done);
    _pending = pending;
    notifyListeners();
  }

  Future<void> _refreshPending() async {
    final db = _db;
    final uid = _uid;
    if (db == null || uid == null) return;
    final pending = await db.pendingCount(uid);
    if (uid != _uid || pending == _pending) return;
    _pending = pending;
    notifyListeners();
  }

  /// Sinkronkan sekarang (tombol di Pengaturan). True bila berhasil.
  Future<bool> syncNow() async {
    final sync = _sync;
    if (sync == null) return false;
    final ok = await sync.pushPending();
    await _refreshPending();
    return ok;
  }

  /// Jalankan penulisan DB di belakang layar, lalu coba kirim ke cloud.
  void _persist(Future<void> Function(LocalDb db, String uid) op) {
    final db = _db;
    final uid = _uid;
    if (db == null || uid == null) return;
    op(db, uid).then((_) {
      _refreshPending();
      _sync?.pushPending().then((_) => _refreshPending());
    }).catchError((Object e) {
      debugPrint('Gagal menulis ke SQLite: $e');
    });
  }

  int doneCountOn(DateTime date) {
    return _habits.where((h) => isDoneOn(h.id, date)).length;
  }

  Habit? byId(String id) {
    for (final h in _habits) {
      if (h.id == id) return h;
    }
    return null;
  }

  bool isDoneOn(String habitId, DateTime date) {
    return _doneDates[habitId]?.contains(dateKey(date)) ?? false;
  }

  bool isDoneToday(String habitId) => isDoneOn(habitId, today);

  int streakOf(String habitId) {
    return currentStreak(_doneDates[habitId] ?? const <String>{}, today);
  }

  int bestStreakOf(String habitId) {
    return longestStreak(_doneDates[habitId] ?? const <String>{});
  }

  int weekCountOf(String habitId) {
    return doneInWeek(_doneDates[habitId] ?? const <String>{}, today);
  }

  double weekProgressOf(Habit habit) {
    return weeklyProgress(weekCountOf(habit.id), habit.weeklyTarget);
  }

  /// Jumlah kebiasaan selesai untuk Senin..Minggu minggu ini.
  List<int> weekDayDoneCounts() {
    final start = startOfWeek(today);
    return List<int>.generate(7, (i) {
      final day = addDays(start, i);
      return _habits.where((h) => isDoneOn(h.id, day)).length;
    });
  }

  double get weekCompletionRate {
    final target = _habits.fold<int>(0, (sum, h) => sum + h.weeklyTarget);
    final done = _habits.fold<int>(0, (sum, h) => sum + weekCountOf(h.id));
    return weeklyProgress(done, target);
  }

  List<HabitLog> logsOf(String habitId, {int limit = 5}) {
    final keys = (_doneDates[habitId] ?? const <String>{}).toList()
      ..sort((a, b) => b.compareTo(a));
    return keys
        .take(limit)
        .map((k) => HabitLog(habitId: habitId, date: k, done: true))
        .toList();
  }

  Habit addHabit({
    required String name,
    required int weeklyTarget,
    String? reminderTime,
  }) {
    final habit = Habit(
      id: 'h${DateTime.now().microsecondsSinceEpoch}_${_nextId++}',
      name: name.trim(),
      weeklyTarget: weeklyTarget,
      reminderTime: reminderTime,
      createdAt: _clock(),
    );
    _habits.add(habit);
    _persist((db, uid) => db.insertHabit(uid, habit));
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit updated) {
    final index = _habits.indexWhere((h) => h.id == updated.id);
    if (index == -1) return;
    _habits[index] = updated;
    _persist((db, uid) => db.updateHabit(uid, updated));
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    _doneDates.remove(id);
    _persist((db, uid) => db.markHabitDeleted(id));
    notifyListeners();
  }

  /// Centang atau batalkan centang pada [date]. Tanggal depan diabaikan.
  void toggleOn(String habitId, DateTime date) {
    if (dateOnly(date).isAfter(today)) return;
    final key = dateKey(date);
    final set = _doneDates.putIfAbsent(habitId, () => <String>{});
    if (!set.remove(key)) {
      set.add(key);
    }
    final nowDone = set.contains(key);
    _persist((db, uid) => db.setLog(uid, habitId, key, nowDone));
    notifyListeners();
  }

  void toggleToday(String habitId) => toggleOn(habitId, today);

  /// Data contoh (tidak dipakai di aplikasi; berguna untuk test).
  void loadDemoData() {
    if (_habits.isNotEmpty) return;
    final belajar = addHabit(
      name: 'Belajar 1 jam',
      weeklyTarget: 5,
      reminderTime: '19:00',
    );
    addHabit(name: 'Olahraga pagi', weeklyTarget: 3, reminderTime: '06:00');
    addHabit(
      name: 'Tidur sebelum 23.00',
      weeklyTarget: 7,
      reminderTime: '22:00',
    );
    toggleOn(belajar.id, addDays(today, -1));
    toggleOn(belajar.id, addDays(today, -2));
  }
}