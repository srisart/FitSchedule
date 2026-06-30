import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = kIsWeb
        ? 'fitschedule.db'
        : join(await getDatabasesPath(), 'fitschedule.db');
    return openDatabase(
      dbPath,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE workout_programs (
        id TEXT PRIMARY KEY, name TEXT NOT NULL,
        description TEXT, active_days TEXT NOT NULL, created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE exercises (
        id TEXT PRIMARY KEY, name TEXT NOT NULL,
        muscle_group TEXT NOT NULL, type TEXT NOT NULL, is_custom INTEGER DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE program_exercises (
        id TEXT PRIMARY KEY, program_id TEXT NOT NULL, exercise_id TEXT NOT NULL,
        sets INTEGER, reps INTEGER, duration_sec INTEGER,
        weight_kg REAL, order_index INTEGER NOT NULL,
        FOREIGN KEY (program_id) REFERENCES workout_programs(id) ON DELETE CASCADE,
        FOREIGN KEY (exercise_id) REFERENCES exercises(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE workout_logs (
        id TEXT PRIMARY KEY, program_id TEXT NOT NULL, date TEXT NOT NULL,
        duration_min INTEGER, calories INTEGER, notes TEXT, completed INTEGER DEFAULT 0,
        FOREIGN KEY (program_id) REFERENCES workout_programs(id)
      )
    ''');
    await _seedExercises(db);
  }

  Future<void> _seedExercises(Database db) async {
    final exercises = [
      {
        'id': 'e1',
        'name': 'Bench Press',
        'muscle_group': 'chest',
        'type': 'strength',
        'is_custom': 0
      },
      {
        'id': 'e2',
        'name': 'Pull Up',
        'muscle_group': 'back',
        'type': 'strength',
        'is_custom': 0
      },
      {
        'id': 'e3',
        'name': 'Squat',
        'muscle_group': 'legs',
        'type': 'strength',
        'is_custom': 0
      },
      {
        'id': 'e4',
        'name': 'Deadlift',
        'muscle_group': 'back',
        'type': 'strength',
        'is_custom': 0
      },
      {
        'id': 'e5',
        'name': 'Running',
        'muscle_group': 'cardio',
        'type': 'cardio',
        'is_custom': 0
      },
      {
        'id': 'e6',
        'name': 'Plank',
        'muscle_group': 'core',
        'type': 'strength',
        'is_custom': 0
      },
      {
        'id': 'e7',
        'name': 'Shoulder Press',
        'muscle_group': 'shoulders',
        'type': 'strength',
        'is_custom': 0
      },
      {
        'id': 'e8',
        'name': 'Bicep Curl',
        'muscle_group': 'arms',
        'type': 'strength',
        'is_custom': 0
      },
    ];
    for (final e in exercises) {
      await db.insert('exercises', e);
    }
  }

  // --- WorkoutProgram ---
  Future<List<Map<String, dynamic>>> getPrograms() async {
    final db = await database;
    return db.query('workout_programs', orderBy: 'created_at DESC');
  }

  Future<Map<String, dynamic>?> getProgram(String id) async {
    final db = await database;
    final rows =
        await db.query('workout_programs', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> insertProgram(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert('workout_programs', data);
  }

  Future<void> updateProgram(Map<String, dynamic> data) async {
    final db = await database;
    await db.update(
      'workout_programs',
      data,
      where: 'id = ?',
      whereArgs: [data['id']],
    );
  }

  Future<void> deleteProgram(String id) async {
    final db = await database;
    await db.delete('program_exercises', where: 'program_id = ?', whereArgs: [id]);
    await db.delete('workout_programs', where: 'id = ?', whereArgs: [id]);
  }

  // --- Exercise ---
  Future<List<Map<String, dynamic>>> getExercises() async {
    final db = await database;
    return db.query('exercises', orderBy: 'name ASC');
  }

  Future<void> insertExercise(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert('exercises', data);
  }

  Future<void> deleteExercise(String id) async {
    final db = await database;
    await db.delete('exercises', where: 'id = ?', whereArgs: [id]);
  }

  // --- ProgramExercise ---
  Future<List<Map<String, dynamic>>> getProgramExercises(String programId) async {
    final db = await database;
    return db.rawQuery('''
      SELECT pe.*, e.name as exercise_name, e.muscle_group, e.type
      FROM program_exercises pe
      JOIN exercises e ON pe.exercise_id = e.id
      WHERE pe.program_id = ?
      ORDER BY pe.order_index ASC
    ''', [programId]);
  }

  Future<int> getProgramExerciseCount(String programId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM program_exercises WHERE program_id = ?',
      [programId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> insertProgramExercise(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert('program_exercises', data);
  }

  Future<void> deleteProgramExercise(String id) async {
    final db = await database;
    await db.delete('program_exercises', where: 'id = ?', whereArgs: [id]);
  }

  // --- WorkoutLog ---
  Future<List<Map<String, dynamic>>> getLogs({String? date}) async {
    final db = await database;
    if (date != null) {
      return db.rawQuery('''
        SELECT wl.*, wp.name as program_name
        FROM workout_logs wl
        JOIN workout_programs wp ON wl.program_id = wp.id
        WHERE wl.date = ?
        ORDER BY wl.date DESC
      ''', [date]);
    }
    return db.rawQuery('''
      SELECT wl.*, wp.name as program_name
      FROM workout_logs wl
      JOIN workout_programs wp ON wl.program_id = wp.id
      ORDER BY wl.date DESC
    ''');
  }

  Future<List<Map<String, dynamic>>> getCompletedLogs() async {
    final db = await database;
    return db.query(
      'workout_logs',
      where: 'completed = ?',
      whereArgs: [1],
      orderBy: 'date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getLogsInRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await database;
    return db.query(
      'workout_logs',
      where: 'date >= ? AND date <= ? AND completed = ?',
      whereArgs: [
        _formatDate(start),
        _formatDate(end),
        1,
      ],
      orderBy: 'date ASC',
    );
  }

  Future<Map<String, dynamic>?> getLogForProgramToday(
    String programId,
    String date,
  ) async {
    final db = await database;
    final rows = await db.query(
      'workout_logs',
      where: 'program_id = ? AND date = ?',
      whereArgs: [programId, date],
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> insertLog(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert('workout_logs', data);
  }

  Future<void> updateLog(Map<String, dynamic> data) async {
    final db = await database;
    await db.update(
      'workout_logs',
      data,
      where: 'id = ?',
      whereArgs: [data['id']],
    );
  }

  Future<List<Map<String, dynamic>>> getMuscleGroupStats() async {
    final db = await database;
    return db.rawQuery('''
      SELECT e.muscle_group, COUNT(*) as count
      FROM program_exercises pe
      JOIN exercises e ON pe.exercise_id = e.id
      GROUP BY e.muscle_group
      ORDER BY count DESC
    ''');
  }

  String _formatDate(DateTime date) =>
      date.toIso8601String().split('T').first;
}
