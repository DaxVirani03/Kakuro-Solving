import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../domain/entities/puzzle_progress.dart';
import '../../domain/entities/puzzle_stats.dart';
import '../../domain/entities/puzzle_summary.dart';
import '../../domain/repositories/puzzle_repository.dart';
import '../local/puzzle_database.dart';

class SqflitePuzzleRepository implements PuzzleRepository {
  SqflitePuzzleRepository(this._database);

  final PuzzleDatabase _database;

  @override
  Future<void> saveProgress(PuzzleProgress progress) async {
    final db = await _database.db();
    await db.insert(
      'progress',
      <String, Object?>{
        'puzzle_id': progress.puzzleId,
        'payload_json': jsonEncode(progress.toMap()),
        'updated_at': progress.updatedAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<PuzzleProgress?> loadProgress(String puzzleId) async {
    final db = await _database.db();
    final rows = await db.query(
      'progress',
      where: 'puzzle_id = ?',
      whereArgs: <Object?>[puzzleId],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    final payload = rows.first['payload_json']! as String;
    final map = jsonDecode(payload) as Map<String, Object?>;
    return PuzzleProgress.fromMap(map);
  }

  @override
  Future<List<PuzzleSummary>> loadRecentPuzzles({int limit = 20}) async {
    final db = await _database.db();
    final rows = await db.query(
      'puzzles',
      orderBy: 'updated_at DESC',
      limit: limit,
    );
    return rows
        .map(
          (Map<String, Object?> row) => PuzzleSummary(
            puzzleId: row['puzzle_id']! as String,
            title: row['title']! as String,
            lastOpened: DateTime.parse(row['updated_at']! as String),
            completed: (row['completed']! as int) == 1,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<void> upsertPuzzleMetadata({
    required String puzzleId,
    required String title,
    required bool completed,
  }) async {
    final db = await _database.db();
    await db.insert(
      'puzzles',
      <String, Object?>{
        'puzzle_id': puzzleId,
        'title': title,
        'completed': completed ? 1 : 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<PuzzleStats> loadStats() async {
    final db = await _database.db();
    final bestRows = await db.rawQuery('SELECT MIN(duration_ms) AS best FROM solve_events');
    final avgRows = await db.rawQuery('SELECT AVG(error_count) AS avg_error FROM solve_events');
    final countRows = await db.rawQuery('SELECT COUNT(*) AS count FROM solve_events');

    return PuzzleStats(
      bestMillis: (bestRows.first['best'] as int?),
      streakDays: 0,
      averageErrors: (avgRows.first['avg_error'] as num?)?.toDouble() ?? 0,
      completedCount: (countRows.first['count'] as int?) ?? 0,
    );
  }
}
