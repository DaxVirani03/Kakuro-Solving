import 'package:flutter_test/flutter_test.dart';
import 'package:kakuro_solver/features/puzzle/domain/entities/cell.dart';
import 'package:kakuro_solver/features/puzzle/domain/entities/grid_position.dart';
import 'package:kakuro_solver/features/puzzle/domain/entities/puzzle_definition.dart';
import 'package:kakuro_solver/features/puzzle/domain/entities/run_definition.dart';
import 'package:kakuro_solver/features/puzzle/domain/services/validation_engine.dart';
import 'package:kakuro_solver/features/puzzle/domain/validation/run_validation_result.dart';

void main() {
  group('ValidationEngine', () {
    late PuzzleDefinition puzzle;
    const GridPosition a = GridPosition(0, 0);
    const GridPosition b = GridPosition(0, 1);
    const GridPosition c = GridPosition(1, 0);
    const GridPosition d = GridPosition(1, 1);

    setUp(() {
      final cells = <GridPosition, PuzzleCell>{
        a: const PlayableCell(position: a),
        b: const PlayableCell(position: b),
        c: const PlayableCell(position: c),
        d: const PlayableCell(position: d),
      };
      final runs = <String, RunDefinition>{
        'A': const RunDefinition(
          id: 'A',
          orientation: RunOrientation.across,
          sum: 4,
          cells: <GridPosition>[a, b],
        ),
      };
      puzzle = PuzzleDefinition(
        id: 'p',
        title: 't',
        width: 2,
        height: 2,
        cells: cells,
        runs: runs,
        runIdsByCell: <GridPosition, List<String>>{
          a: <String>['A'],
          b: <String>['A'],
        },
      );
    });

    test('flags duplicate values as invalid', () {
      const engine = ValidationEngine();
      final cells = <GridPosition, PuzzleCell>{
        a: const PlayableCell(position: a, value: 2),
        b: const PlayableCell(position: b, value: 2),
      };
      final result = engine.validateRun(run: puzzle.runs['A']!, puzzle: puzzle, cells: cells);
      expect(result.status, RunStatus.invalid);
      expect(result.hasDuplicate, isTrue);
    });

    test('returns valid when completed exactly', () {
      const engine = ValidationEngine();
      final cells = <GridPosition, PuzzleCell>{
        a: const PlayableCell(position: a, value: 1),
        b: const PlayableCell(position: b, value: 3),
      };
      final result = engine.validateRun(run: puzzle.runs['A']!, puzzle: puzzle, cells: cells);
      expect(result.status, RunStatus.valid);
      expect(result.currentSum, 4);
    });

    test('flags impossible partials', () {
      const engine = ValidationEngine();
      final cells = <GridPosition, PuzzleCell>{
        a: const PlayableCell(position: a, value: 9),
        b: const PlayableCell(position: b),
      };
      final result = engine.validateRun(run: puzzle.runs['A']!, puzzle: puzzle, cells: cells);
      expect(result.status, RunStatus.invalid);
      expect(result.isImpossible || result.hasOverflow, isTrue);
    });
  });
}
