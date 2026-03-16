import '../entities/cell.dart';
import '../entities/grid_position.dart';
import '../entities/puzzle_definition.dart';
import '../entities/run_definition.dart';

class PuzzleDefinitionBuilder {
  const PuzzleDefinitionBuilder._();

  static PuzzleDefinition build({
    required String id,
    required String title,
    required int width,
    required int height,
    required Map<GridPosition, PuzzleCell> cells,
  }) {
    final Map<String, RunDefinition> runs = <String, RunDefinition>{};
    final Map<GridPosition, List<String>> runIdsByCell = <GridPosition, List<String>>{};
    int acrossIndex = 1;
    int downIndex = 1;

    for (int row = 0; row < height; row += 1) {
      for (int column = 0; column < width; column += 1) {
        final GridPosition position = GridPosition(row, column);
        final PuzzleCell? cell = cells[position];
        if (cell is! ClueCell) {
          continue;
        }

        if (cell.acrossSum != null) {
          final List<GridPosition> acrossCells = _scanPlayableCells(
            cells: cells,
            startRow: row,
            startColumn: column + 1,
            rowStep: 0,
            columnStep: 1,
          );
          if (acrossCells.isNotEmpty) {
            final String runId = 'A$acrossIndex';
            acrossIndex += 1;
            runs[runId] = RunDefinition(
              id: runId,
              orientation: RunOrientation.across,
              sum: cell.acrossSum!,
              cells: acrossCells,
            );
            for (final GridPosition playPosition in acrossCells) {
              runIdsByCell.putIfAbsent(playPosition, () => <String>[]).add(runId);
            }
          }
        }

        if (cell.downSum != null) {
          final List<GridPosition> downCells = _scanPlayableCells(
            cells: cells,
            startRow: row + 1,
            startColumn: column,
            rowStep: 1,
            columnStep: 0,
          );
          if (downCells.isNotEmpty) {
            final String runId = 'D$downIndex';
            downIndex += 1;
            runs[runId] = RunDefinition(
              id: runId,
              orientation: RunOrientation.down,
              sum: cell.downSum!,
              cells: downCells,
            );
            for (final GridPosition playPosition in downCells) {
              runIdsByCell.putIfAbsent(playPosition, () => <String>[]).add(runId);
            }
          }
        }
      }
    }

    return PuzzleDefinition(
      id: id,
      title: title,
      width: width,
      height: height,
      cells: Map<GridPosition, PuzzleCell>.unmodifiable(cells),
      runs: Map<String, RunDefinition>.unmodifiable(runs),
      runIdsByCell: runIdsByCell.map(
        (GridPosition key, List<String> value) => MapEntry<GridPosition, List<String>>(
          key,
          List<String>.unmodifiable(value),
        ),
      ),
    );
  }

  static List<GridPosition> _scanPlayableCells({
    required Map<GridPosition, PuzzleCell> cells,
    required int startRow,
    required int startColumn,
    required int rowStep,
    required int columnStep,
  }) {
    final List<GridPosition> positions = <GridPosition>[];
    int row = startRow;
    int column = startColumn;

    while (true) {
      final GridPosition position = GridPosition(row, column);
      final PuzzleCell? cell = cells[position];
      if (cell is! PlayableCell) {
        break;
      }
      positions.add(position);
      row += rowStep;
      column += columnStep;
    }

    return positions;
  }
}
