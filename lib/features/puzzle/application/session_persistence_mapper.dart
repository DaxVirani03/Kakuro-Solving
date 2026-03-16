import '../domain/entities/cell.dart';
import '../domain/entities/grid_position.dart';
import '../domain/entities/puzzle_progress.dart';
import 'puzzle_session_state.dart';

PuzzleProgress mapSessionToProgress(PuzzleSessionState state) {
  final Map<String, int?> cellValues = <String, int?>{};
  final Map<String, List<int>> notes = <String, List<int>>{};
  final Map<String, String> comments = <String, String>{};

  for (final MapEntry<GridPosition, PuzzleCell> entry in state.cells.entries) {
    final PuzzleCell cell = entry.value;
    if (cell is! PlayableCell) {
      continue;
    }
    final String key = entry.key.key;
    cellValues[key] = cell.value;
    notes[key] = cell.candidateNotes.toList()..sort();
    if (cell.userComment != null && cell.userComment!.trim().isNotEmpty) {
      comments[key] = cell.userComment!;
    }
  }

  return PuzzleProgress(
    puzzleId: state.puzzle.id,
    cellValues: cellValues,
    candidateNotes: notes,
    comments: comments,
    elapsedMillis: state.elapsed.inMilliseconds,
    updatedAt: DateTime.now(),
  );
}
