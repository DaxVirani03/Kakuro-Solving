import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local/puzzle_database.dart';
import '../data/repositories/sqflite_puzzle_repository.dart';
import '../domain/entities/cell.dart';
import '../domain/entities/grid_position.dart';
import '../domain/entities/puzzle_definition.dart';
import '../domain/entities/run_definition.dart';
import '../domain/repositories/puzzle_repository.dart';
import '../domain/services/validation_engine.dart';
import '../domain/validation/run_validation_result.dart';
import 'puzzle_session_notifier.dart';
import 'puzzle_session_state.dart';

final validationEngineProvider = Provider<ValidationEngine>((_) => const ValidationEngine());
final puzzleDatabaseProvider = Provider<PuzzleDatabase>((_) => PuzzleDatabase());
final puzzleRepositoryProvider = Provider<PuzzleRepository>((Ref ref) {
  return SqflitePuzzleRepository(ref.watch(puzzleDatabaseProvider));
});

final activePuzzleProvider = StateProvider<PuzzleDefinition?>((_) => null);

final demoPuzzleProvider = Provider<PuzzleDefinition>((_) {
  const GridPosition c00 = GridPosition(0, 0);
  const GridPosition c01 = GridPosition(0, 1);
  const GridPosition c02 = GridPosition(0, 2);
  const GridPosition c03 = GridPosition(0, 3);
  const GridPosition c04 = GridPosition(0, 4);
  const GridPosition c10 = GridPosition(1, 0);
  const GridPosition c11 = GridPosition(1, 1);
  const GridPosition c12 = GridPosition(1, 2);
  const GridPosition c13 = GridPosition(1, 3);
  const GridPosition c14 = GridPosition(1, 4);
  const GridPosition c20 = GridPosition(2, 0);
  const GridPosition c21 = GridPosition(2, 1);
  const GridPosition c22 = GridPosition(2, 2);
  const GridPosition c23 = GridPosition(2, 3);
  const GridPosition c24 = GridPosition(2, 4);
  const GridPosition c30 = GridPosition(3, 0);
  const GridPosition c31 = GridPosition(3, 1);
  const GridPosition c32 = GridPosition(3, 2);
  const GridPosition c33 = GridPosition(3, 3);
  const GridPosition c34 = GridPosition(3, 4);
  const GridPosition c40 = GridPosition(4, 0);
  const GridPosition c41 = GridPosition(4, 1);
  const GridPosition c42 = GridPosition(4, 2);
  const GridPosition c43 = GridPosition(4, 3);
  const GridPosition c44 = GridPosition(4, 4);

  final Map<GridPosition, PuzzleCell> cells = <GridPosition, PuzzleCell>{
    c00: const BlockCell(position: c00),
    c01: const ClueCell(position: c01, downSum: 4),
    c02: const ClueCell(position: c02, downSum: 3),
    c03: const BlockCell(position: c03),
    c04: const BlockCell(position: c04),
    c10: const ClueCell(position: c10, acrossSum: 4),
    c11: const PlayableCell(position: c11),
    c12: const PlayableCell(position: c12),
    c13: const BlockCell(position: c13),
    c14: const BlockCell(position: c14),
    c20: const ClueCell(position: c20, acrossSum: 3),
    c21: const PlayableCell(position: c21),
    c22: const PlayableCell(position: c22),
    c23: const BlockCell(position: c23),
    c24: const BlockCell(position: c24),
    c30: const BlockCell(position: c30),
    c31: const BlockCell(position: c31),
    c32: const BlockCell(position: c32),
    c33: const BlockCell(position: c33),
    c34: const BlockCell(position: c34),
    c40: const BlockCell(position: c40),
    c41: const BlockCell(position: c41),
    c42: const BlockCell(position: c42),
    c43: const BlockCell(position: c43),
    c44: const BlockCell(position: c44),
  };

  final Map<String, RunDefinition> runs = <String, RunDefinition>{
    'A1': const RunDefinition(
      id: 'A1',
      orientation: RunOrientation.across,
      sum: 4,
      cells: <GridPosition>[c11, c12],
    ),
    'A2': const RunDefinition(
      id: 'A2',
      orientation: RunOrientation.across,
      sum: 3,
      cells: <GridPosition>[c21, c22],
    ),
    'D1': const RunDefinition(
      id: 'D1',
      orientation: RunOrientation.down,
      sum: 4,
      cells: <GridPosition>[c11, c21],
    ),
    'D2': const RunDefinition(
      id: 'D2',
      orientation: RunOrientation.down,
      sum: 3,
      cells: <GridPosition>[c12, c22],
    ),
  };

  final Map<GridPosition, List<String>> runIdsByCell = <GridPosition, List<String>>{
    c11: const <String>['A1', 'D1'],
    c12: const <String>['A1', 'D2'],
    c21: const <String>['A2', 'D1'],
    c22: const <String>['A2', 'D2'],
  };

  return PuzzleDefinition(
    id: 'demo-1',
    title: 'Demo Kakuro',
    width: 5,
    height: 5,
    cells: cells,
    runs: runs,
    runIdsByCell: runIdsByCell,
  );
});

final puzzleSessionProvider =
    StateNotifierProvider<PuzzleSessionNotifier, PuzzleSessionState>((Ref ref) {
  final PuzzleDefinition puzzle = ref.watch(activePuzzleProvider) ?? ref.watch(demoPuzzleProvider);
  final ValidationEngine engine = ref.watch(validationEngineProvider);
  final PuzzleRepository repository = ref.watch(puzzleRepositoryProvider);
  final Map<String, RunValidationResult> initialValidation =
      engine.validateAll(puzzle: puzzle, cells: puzzle.cells);
  final PuzzleSessionState initial = PuzzleSessionState(
    puzzle: puzzle,
    cells: puzzle.cells,
    validationResults: initialValidation,
  );
  return PuzzleSessionNotifier(
    initial: initial,
    validationEngine: engine,
    repository: repository,
  );
});
