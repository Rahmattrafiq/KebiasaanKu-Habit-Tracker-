import 'package:flutter/foundation.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../storage/local_db.dart';
import '../utils/date_helper.dart';
import '../utils/habit_stats.dart';

/// State kebiasaan. Data disimpan di memori untuk UI dan ditulis
/// ke SQLite (write-through) bila [LocalDb] diberikan.
/// TODO(Firestore): sinkronkan data dengan synced = 0 saat online.
class HabitState extends ChangeNotifier {
  HabitState({DateTime Function()? clock, LocalDb? db})
      : _clock = clock ?? DateTime.now,
        _db = db;

  final DateTime Function() _clock;
  final LocalDb? _db; // null = hanya memori (berguna untuk unit test)
  final List<Habit> _habits = [];
  final Map<String, Set<String>> _doneDates = {};
  int _nextId = 1;

  DateTime get today => dateOnly(_clock());
  List<Habit> get habits => List.unmodifiable(_habits);
  int get totalCount => _habits.length;
  int get doneTodayCount => _habits.where((h) => isDoneToday(h.id)).length;

  /// Muat data dari SQLite. Panggil sekali saat aplikasi dibuka.
  Future<void> load() async {
    final db = _db;
    if (db == null) return;
    final habits = await db.getHabits();
    final done = await db.getDoneDates();
    _habits
      ..clear()
      ..addAll(habits);
    _doneDates
      ..clear()
      ..addAll(done);
    notifyListeners();
  }

  /// Jalankan penulisan DB di belakang layar; error dicatat, tidak membuat crash.
  void _persist(Future<void> Function(LocalDb db) op) {
    final db = _db;
    if (db == null) return;
    op(db).catchError((Object e) {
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
    _persist((db) => db.insertHabit(habit));
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit updated) {
    final index = _habits.indexWhere((h) => h.id == updated.id);
    if (index == -1) return;
    _habits[index] = updated;
    _persist((db) => db.updateHabit(updated));
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    _doneDates.remove(id);
    _persist((db) => db.deleteHabit(id));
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
    _persist((db) => db.setLog(habitId, key, nowDone));
    notifyListeners();
  }

  void toggleToday(String habitId) => toggleOn(habitId, today);

  /// Data contoh (tidak dipanggil dari main.dart lagi; berguna untuk test).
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