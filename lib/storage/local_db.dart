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
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE habits (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            weekly_target INTEGER NOT NULL,
            reminder_time TEXT,
            created_at TEXT NOT NULL,
            synced INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE habit_logs (
            id TEXT PRIMARY KEY,
            habit_id TEXT NOT NULL,
            date TEXT NOT NULL,
            done INTEGER NOT NULL DEFAULT 0,
            synced INTEGER NOT NULL DEFAULT 0,
            UNIQUE (habit_id, date),
            FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  // ---------- habits ----------

  Future<List<Habit>> getHabits() async {
    final db = await _database;
    final rows = await db.query('habits', orderBy: 'created_at ASC');
    return rows.map(Habit.fromMap).toList();
  }

  Future<void> insertHabit(Habit habit) async {
    final db = await _database;
    await db.insert(
      'habits',
      {...habit.toMap(), 'synced': 0},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateHabit(Habit habit) async {
    final db = await _database;
    await db.update(
      'habits',
      {...habit.toMap(), 'synced': 0},
      where: 'id = ?',
      whereArgs: [habit.id],
    );
  }

  Future<void> deleteHabit(String id) async {
    final db = await _database;
    // habit_logs ikut terhapus lewat ON DELETE CASCADE.
    await db.delete('habits', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- habit_logs ----------

  /// Peta habitId -> kumpulan tanggal 'yyyy-MM-dd' yang selesai.
  Future<Map<String, Set<String>>> getDoneDates() async {
    final db = await _database;
    final rows = await db.query(
      'habit_logs',
      columns: ['habit_id', 'date'],
      where: 'done = ?',
      whereArgs: [1],
    );
    final result = <String, Set<String>>{};
    for (final row in rows) {
      final id = row['habit_id'] as String;
      result.putIfAbsent(id, () => <String>{}).add(row['date'] as String);
    }
    return result;
  }

  /// Upsert satu log. Dibatalkan = done 0 (bukan dihapus), supaya
  /// perubahan tetap bisa disinkronkan ke Firestore nanti.
  Future<void> setLog(String habitId, String date, bool done) async {
    final db = await _database;
    await db.insert(
      'habit_logs',
      {
        'id': '${habitId}_$date',
        'habit_id': habitId,
        'date': date,
        'done': done ? 1 : 0,
        'synced': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}