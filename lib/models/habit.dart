class Habit {
  final String id;
  final String name;
  final int weeklyTarget;
  final String? reminderTime; // format 'HH:mm'
  final DateTime createdAt;

  const Habit({
    required this.id,
    required this.name,
    required this.weeklyTarget,
    this.reminderTime,
    required this.createdAt,
  });

  Habit copyWith({
    String? name,
    int? weeklyTarget,
    String? reminderTime,
    bool clearReminder = false,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      weeklyTarget: weeklyTarget ?? this.weeklyTarget,
      reminderTime: clearReminder ? null : (reminderTime ?? this.reminderTime),
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'weekly_target': weeklyTarget,
        'reminder_time': reminderTime,
        'created_at': createdAt.toIso8601String(),
      };

  factory Habit.fromMap(Map<String, Object?> map) => Habit(
        id: map['id'] as String,
        name: map['name'] as String,
        weeklyTarget: (map['weekly_target'] as num).toInt(),
        reminderTime: map['reminder_time'] as String?,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}