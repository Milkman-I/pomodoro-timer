import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../domain/models/timer_session.dart';

/// SQLite storage for completed focus sessions across all days.
class DatabaseService {
  DatabaseService._(this._db);

  final Database _db;

  static Future<DatabaseService> create() async {
    final dbDir = await getDatabasesPath();
    final path = p.join(dbDir, 'cozy_pomodoro.db');
    final db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE sessions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            started_at INTEGER NOT NULL,
            completed_at INTEGER NOT NULL,
            duration_seconds INTEGER NOT NULL,
            local_date TEXT NOT NULL,
            theme_id TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_sessions_local_date ON sessions(local_date)',
        );
      },
    );
    return DatabaseService._(db);
  }

  Future<int> insertSession(TimerSession session) =>
      _db.insert('sessions', session.toMap());

  Future<List<TimerSession>> getAllSessions() async {
    final rows = await _db.query(
      'sessions',
      orderBy: 'completed_at DESC',
    );
    return rows.map(TimerSession.fromMap).toList();
  }
}
