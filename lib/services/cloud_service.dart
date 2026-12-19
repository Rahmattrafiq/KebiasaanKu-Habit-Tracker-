import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/habit.dart';

/// Perubahan data kebiasaan dari cloud. [habit] null berarti dokumen dihapus.
class HabitChange {
  HabitChange.upsert(Habit this.habit) : id = habit.id;
  HabitChange.remove(this.id) : habit = null;

  final String id;
  final Habit? habit;
}

/// Perubahan data log harian dari cloud.
class LogChange {
  const LogChange.upsert({
    required this.id,
    required this.habitId,
    required this.date,
    required this.done,
  }) : isRemoved = false;

  const LogChange.remove(this.id)
      : habitId = '',
        date = '',
        done = false,
        isRemoved = true;

  final String id;
  final String habitId;
  final String date;
  final bool done;
  final bool isRemoved;
}

/// Antarmuka penyimpanan cloud. Dibuat abstrak agar mudah diganti fake saat test.
abstract class CloudService {
  Stream<List<HabitChange>> watchHabitChanges(String uid);
  Stream<List<LogChange>> watchLogChanges(String uid);
  Stream<int> watchHabitCount(String uid);

  Future<void> upsertHabit(String uid, Habit habit);
  Future<void> deleteHabit(String uid, String habitId);
  Future<void> upsertLog(String uid, String habitId, String date, bool done);
}

class FirestoreCloudService implements CloudService {
  FirestoreCloudService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _habits(String uid) =>
      _firestore.collection('users').doc(uid).collection('habits');

  CollectionReference<Map<String, dynamic>> _logs(String uid) =>
      _firestore.collection('users').doc(uid).collection('logs');

  @override
  Stream<List<HabitChange>> watchHabitChanges(String uid) {
    return _habits(uid).snapshots().map((snapshot) {
      return snapshot.docChanges.map((change) {
        if (change.type == DocumentChangeType.removed) {
          return HabitChange.remove(change.doc.id);
        }
        final data = change.doc.data()!;
        return HabitChange.upsert(
          Habit(
            id: change.doc.id,
            name: data['name'] as String,
            weeklyTarget: (data['weeklyTarget'] as num).toInt(),
            reminderTime: data['reminderTime'] as String?,
            createdAt: DateTime.parse(data['createdAt'] as String),
          ),
        );
      }).toList();
    });
  }

  @override
  Stream<List<LogChange>> watchLogChanges(String uid) {
    return _logs(uid).snapshots().map((snapshot) {
      return snapshot.docChanges.map((change) {
        if (change.type == DocumentChangeType.removed) {
          return LogChange.remove(change.doc.id);
        }
        final data = change.doc.data()!;
        return LogChange.upsert(
          id: change.doc.id,
          habitId: data['habitId'] as String,
          date: data['date'] as String,
          done: data['done'] as bool,
        );
      }).toList();
    });
  }

  @override
  Stream<int> watchHabitCount(String uid) =>
      _habits(uid).snapshots().map((snapshot) => snapshot.docs.length);

  @override
  Future<void> upsertHabit(String uid, Habit habit) {
    return _habits(uid).doc(habit.id).set({
      'name': habit.name,
      'weeklyTarget': habit.weeklyTarget,
      'reminderTime': habit.reminderTime,
      'createdAt': habit.createdAt.toIso8601String(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteHabit(String uid, String habitId) async {
    final logs = await _logs(uid).where('habitId', isEqualTo: habitId).get();
    final batch = _firestore.batch();
    for (final doc in logs.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_habits(uid).doc(habitId));
    await batch.commit();
  }

  @override
  Future<void> upsertLog(String uid, String habitId, String date, bool done) {
    return _logs(uid).doc('${habitId}_$date').set({
      'habitId': habitId,
      'date': date,
      'done': done,
    });
  }
}