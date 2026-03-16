import 'package:flutter_test/flutter_test.dart';
import 'package:kakuro_solver/features/puzzle/application/puzzle_session_notifier.dart';
import 'package:kakuro_solver/features/puzzle/application/puzzle_session_state.dart';
import 'package:kakuro_solver/features/puzzle/domain/entities/cell.dart';
import 'package:kakuro_solver/features/puzzle/domain/entities/grid_position.dart';
import 'package:kakuro_solver/features/puzzle/domain/entities/puzzle_definition.dart';
import 'package:kakuro_solver/features/puzzle/domain/entities/puzzle_progress.dart';
import 'package:kakuro_solver/features/puzzle/domain/entities/puzzle_stats.dart';
import 'package:kakuro_solver/features/puzzle/domain/entities/puzzle_summary.dart';
import 'package:kakuro_solver/features/puzzle/domain/entities/run_definition.dart';
import 'package:kakuro_solver/features/puzzle/domain/repositories/puzzle_repository.dart';
import 'package:kakuro_solver/features/puzzle/domain/services/validation_engine.dart';

void main() {
  test('setCellValue updates selected playable cell', () {
    const GridPosition p = GridPosition(0, 0);
    final puzzle = PuzzleDefinition(
      id: 'id',
      title: 'title',
      width: 1,
      height: 1,
      cells: <GridPosition, PuzzleCell>{
        p: const PlayableCell(position: p),
      },
      runs: const <String, RunDefinition>{},
      runIdsByCell: <GridPosition, List<String>>{},
    );

    final notifier = PuzzleSessionNotifier(
      initial: PuzzleSessionState(puzzle: puzzle, cells: puzzle.cells, validationResults: const {}),
      validationEngine: const ValidationEngine(),
      repository: _FakeRepository(),
    );
    notifier.selectCell(p);
    notifier.setCellValue(7);

    final PlayableCell updated = notifier.state.cells[p]! as PlayableCell;
    expect(updated.value, 7);
    notifier.dispose();
  });
}

class _FakeRepository implements PuzzleRepository {
  @override
  Future<PuzzleProgress?> loadProgress(String puzzleId) async => null;

  @override
  Future<List<PuzzleSummary>> loadRecentPuzzles({int limit = 20}) async => <PuzzleSummary>[];

  @override
  Future<PuzzleStats> loadStats() async => const PuzzleStats(
        bestMillis: null,
        streakDays: 0,
        averageErrors: 0,
        completedCount: 0,
      );

  @override
  Future<void> saveProgress(PuzzleProgress progress) async {}

  @override
  Future<void> upsertPuzzleMetadata({
    required String puzzleId,
    required String title,
    required bool completed,
  }) async {}
}
