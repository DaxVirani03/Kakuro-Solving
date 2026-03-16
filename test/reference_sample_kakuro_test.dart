import 'package:flutter_test/flutter_test.dart';
import 'package:kakuro_solver/features/correction/data/services/reference_sample_kakuro.dart';
import 'package:kakuro_solver/features/puzzle/domain/entities/cell.dart';
import 'package:kakuro_solver/features/puzzle/domain/entities/grid_position.dart';

void main() {
  test('reference sample puzzle builds imported board instead of demo board', () {
    final puzzle = ReferenceSampleKakuro.buildPuzzle();

    expect(puzzle.title, 'Imported Kakuro');
    expect(puzzle.width, 10);
    expect(puzzle.height, 12);
    expect(puzzle.cells[const GridPosition(1, 2)], isA<PlayableCell>());
    expect(puzzle.cells[const GridPosition(1, 1)], isA<ClueCell>());
    expect(puzzle.runs, isNotEmpty);
    expect(puzzle.runIdsByCell[const GridPosition(1, 2)], isNotEmpty);
  });
}
