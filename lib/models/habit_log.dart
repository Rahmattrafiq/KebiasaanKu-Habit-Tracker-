/// Catatan harian: satu kebiasaan pada satu tanggal ('yyyy-MM-dd').
class HabitLog {
  final String habitId;
  final String date;
  final bool done;

  const HabitLog({
    required this.habitId,
    required this.date,
    required this.done,
  });

  Map<String, Object?> toMap() => {
        'habit_id': habitId,
        'date': date,
        'done': done ? 1 : 0,
      };

  factory HabitLog.fromMap(Map<String, Object?> map) => HabitLog(
        habitId: map['habit_id'] as String,
        date: map['date'] as String,
        done: (map['done'] as num) == 1,
      );
}