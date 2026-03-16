import '../entities/puzzle_progress.dart';
import '../entities/puzzle_stats.dart';
import '../entities/puzzle_summary.dart';

abstract class PuzzleRepository {
  Future<void> saveProgress(PuzzleProgress progress);
  Future<PuzzleProgress?> loadProgress(String puzzleId);
  Future<List<PuzzleSummary>> loadRecentPuzzles({int limit = 20});
  Future<void> upsertPuzzleMetadata({
    required String puzzleId,
    required String title,
    required bool completed,
  });
  Future<PuzzleStats> loadStats();
}
