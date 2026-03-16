import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class PuzzleDatabase {
  PuzzleDatabase();

  Database? _database;

  Future<Database> db() async {
    final Database? existing = _database;
    if (existing != null) {
      return existing;
    }
    final baseDir = await getApplicationDocumentsDirectory();
    final dbPath = path.join(baseDir.path, 'kakuro_solver.db');
    final Database opened = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (Database db, int _) async {
        await db.execute('''
          CREATE TABLE puzzles (
            puzzle_id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            completed INTEGER NOT NULL DEFAULT 0,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE progress (
            puzzle_id TEXT PRIMARY KEY,
            payload_json TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            FOREIGN KEY (puzzle_id) REFERENCES puzzles(puzzle_id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE solve_events (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            puzzle_id TEXT NOT NULL,
            duration_ms INTEGER NOT NULL,
            error_count INTEGER NOT NULL,
            completed_at TEXT NOT NULL
          )
        ''');
      },
    );
    _database = opened;
    return opened;
  }
}
