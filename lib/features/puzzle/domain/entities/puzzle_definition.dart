import 'package:flutter/foundation.dart';

import 'cell.dart';
import 'grid_position.dart';
import 'run_definition.dart';

@immutable
class PuzzleDefinition {
  const PuzzleDefinition({
    required this.id,
    required this.title,
    required this.width,
    required this.height,
    required this.cells,
    required this.runs,
    required this.runIdsByCell,
  });

  final String id;
  final String title;
  final int width;
  final int height;
  final Map<GridPosition, PuzzleCell> cells;
  final Map<String, RunDefinition> runs;
  final Map<GridPosition, List<String>> runIdsByCell;

  PuzzleCell cellAt(GridPosition position) {
    final PuzzleCell? cell = cells[position];
    if (cell == null) {
      throw StateError('Cell not found at ${position.key}');
    }
    return cell;
  }
}
