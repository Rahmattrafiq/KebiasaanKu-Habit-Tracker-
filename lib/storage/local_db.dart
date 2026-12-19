import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/habit.dart';

class LocalDb {
  LocalDb({this.path});

  /// Isi hanya untuk testing (misalnya inMemoryDatabasePath).
  final String? path;
  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final dbPath = path ?? p.join(await getDatabasesPath(), 'kebiasaanku.db');
    return openDatabase(
      dbPath,
      version: 2,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE habits (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            weekly_target INTEGER NOT NULL,
            reminder_time TEXT,
            created_at TEXT NOT NULL,
            synced INTEGER NOT NULL DEFAULT 0,
            user_id TEXT NOT NULL DEFAULT '',
            deleted INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE habit_logs (
            id TEXT PRIMARY KEY,
            habit_id TEXT NOT NULL,
            date TEXT NOT NULL,
            done INTEGER NOT NULL DEFAULT 0,
            synced INTEGER NOT NULL DEFAULT 0,
            user_id TEXT NOT NULL DEFAULT '',
            UNIQUE (habit_id, date),
            FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE CASCADE
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE habits ADD COLUMN user_id TEXT NOT NULL DEFAULT ''",
          );
          await db.execute(
            'ALTER TABLE habits ADD COLUMN deleted INTEGER NOT NULL DEFAULT 0',
          );
          await db.execute(
            "ALTER TABLE habit_logs ADD COLUMN user_id TEXT NOT NULL DEFAULT ''",
          );
        }
      },
    );
  }

  // ---------- baca (untuk UI) ----------

  Future<List<Habit>> getHabits(String uid) async {
    final db = await _database;
    final rows = await db.query(
      'habits',
      where: 'user_id = ? AND deleted = 0',
      whereArgs: [uid],
      orderBy: 'created_at ASC',
    );
    return rows.map(Habit.fromMap).toList();
  }

  /// Peta habitId -> kumpulan tanggal 'yyyy-MM-dd' yang selesai.
  Future<Map<String, Set<String>>> getDoneDates(String uid) async {
    final db = await _database;
    final rows = await db.query(
      'habit_logs',
      columns: ['habit_id', 'date'],
      where: 'done = ? AND user_id = ?',
      whereArgs: [1, uid],
    );
    final result = <String, Set<String>>{};
    for (final row in rows) {
      final id = row['habit_id'] as String;
      result.putIfAbsent(id, () => <String>{}).add(row['date'] as String);
    }
    return result;
  }

  // ---------- tulis (perubahan lokal, synced = 0) ----------

  Future<void> insertHabit(String uid, Habit habit) async {
    final db = await _database;
    await db.insert('habits', {
      ...habit.toMap(),
      'user_id': uid,
      'synced': 0,
      'deleted': 0,
    });
  }

  Future<void> updateHabit(String uid, Habit habit) async {
    final db = await _database;
    await db.update(
      'habits',
      {...habit.toMap(), 'synced': 0},
      where: 'id = ? AND user_id = ?',
      whereArgs: [habit.id, uid],
    );
  }

  /// Hapus lunak: ditandai dulu, dihapus permanen setelah cloud ikut terhapus.
  Future<void> markHabitDeleted(String id) async {
    final db = await _database;
    await db.update(
      'habits',
      {'deleted': 1, 'synced': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Upsert satu log. Dibatalkan = done 0 (bukan dihapus), supaya
  /// perubahan tetap bisa disinkronkan ke Firestore.
  Future<void> setLog(String uid, String habitId, String date, bool done) async {
    final db = await _database;
    await db.insert(
      'habit_logs',
      {
        'id': '${habitId}_$date',
        'habit_id': habitId,
        'date': date,
        'done': done ? 1 : 0,
        'synced': 0,
        'user_id': uid,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---------- sinkronisasi: kirim ke cloud ----------

  Future<List<Map<String, Object?>>> pendingHabits(String uid) async {
    final db = await _database;
    return db.query(
      'habits',
      where: 'user_id = ? AND synced = 0',
      whereArgs: [uid],
    );
  }

  Future<List<Map<String, Object?>>> pendingLogs(String uid) async {
    final db = await _database;
    return db.query(
      'habit_logs',
      where: 'user_id = ? AND synced = 0',
      whereArgs: [uid],
    );
  }

  /// Tandai tersinkron HANYA bila data belum berubah sejak dikirim.
  Future<void> markHabitSynced(Habit habit) async {
    final db = await _database;
    await db.update(
      'habits',
      {'synced': 1},
      where: 'id = ? AND deleted = 0 AND name = ? AND weekly_target = ? '
          "AND COALESCE(reminder_time, '') = ?",
      whereArgs: [
        habit.id,
        habit.name,
        habit.weeklyTarget,
        habit.reminderTime ?? '',
      ],
    );
  }

  Future<void> markLogSynced(String id, bool done) async {
    final db = await _database;
    await db.update(
      'habit_logs',
      {'synced': 1},
      where: 'id = ? AND done = ?',
      whereArgs: [id, done ? 1 : 0],
    );
  }

  Future<void> hardDeleteHabit(String id) async {
    final db = await _database;
    await db.delete('habits', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> pendingCount(String uid) async {
    final db = await _database;
    final result = await db.rawQuery(
      'SELECT '
      '(SELECT COUNT(*) FROM habits WHERE user_id = ? AND synced = 0) + '
      '(SELECT COUNT(*) FROM habit_logs WHERE user_id = ? AND synced = 0)',
      [uid, uid],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ---------- sinkronisasi: terima dari cloud ----------

  /// Perubahan lokal yang belum terkirim menang atas data dari cloud.
  Future<void> applyRemoteHabit(String uid, Habit habit) async {
    final db = await _database;
    final rows = await db.query(
      'habits',
      columns: ['synced'],
      where: 'id = ?',
      whereArgs: [habit.id],
      limit: 1,
    );
    final values = {
      ...habit.toMap(),
      'user_id': uid,
      'synced': 1,
      'deleted': 0,
    };
    if (rows.isEmpty) {
      await db.insert('habits', values);
    } else if ((rows.first['synced'] as int) == 1) {
      await db.update('habits', values, where: 'id = ?', whereArgs: [habit.id]);
    }
  }

  Future<void> removeRemoteHabit(String id) async {
    final db = await _database;
    await db.delete('habits', where: 'id = ? AND synced = 1', whereArgs: [id]);
  }

  Future<void> applyRemoteLog(
    String uid, {
    required String id,
    required String habitId,
    required String date,
    required bool done,
  }) async {
    final db = await _database;
    final habit = await db.query(
      'habits',
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [habitId],
      limit: 1,
    );
    if (habit.isEmpty) return;
    final existing = await db.query(
      'habit_logs',
      columns: ['synced'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (existing.isNotEmpty && (existing.first['synced'] as int) == 0) return;
    await db.insert(
      'habit_logs',
      {
        'id': id,
        'habit_id': habitId,
        'date': date,
        'done': done ? 1 : 0,
        'synced': 1,
        'user_id': uid,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeRemoteLog(String id) async {
    final db = await _database;
    await db.delete(
      'habit_logs',
      where: 'id = ? AND synced = 1',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}