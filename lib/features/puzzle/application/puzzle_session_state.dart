import 'package:flutter/foundation.dart';

import '../domain/entities/cell.dart';
import '../domain/entities/grid_position.dart';
import '../domain/entities/puzzle_definition.dart';
import '../domain/validation/run_validation_result.dart';
import '../domain/validation/validation_state.dart';

enum InputMode {
  value,
  pencil,
  comment,
}

@immutable
class SessionSnapshot {
  const SessionSnapshot({
    required this.cells,
    required this.elapsed,
    required this.validationResults,
  });

  final Map<GridPosition, PuzzleCell> cells;
  final Duration elapsed;
  final Map<String, RunValidationResult> validationResults;
}

@immutable
class PuzzleSessionState {
  const PuzzleSessionState({
    required this.puzzle,
    required this.cells,
    required this.validationResults,
    this.validationMode = ValidationMode.soft,
    this.inputMode = InputMode.value,
    this.selectedCell,
    this.elapsed = Duration.zero,
    this.paused = false,
    this.undoStack = const <SessionSnapshot>[],
    this.redoStack = const <SessionSnapshot>[],
  });

  final PuzzleDefinition puzzle;
  final Map<GridPosition, PuzzleCell> cells;
  final Map<String, RunValidationResult> validationResults;
  final ValidationMode validationMode;
  final InputMode inputMode;
  final GridPosition? selectedCell;
  final Duration elapsed;
  final bool paused;
  final List<SessionSnapshot> undoStack;
  final List<SessionSnapshot> redoStack;

  PuzzleSessionState copyWith({
    Map<GridPosition, PuzzleCell>? cells,
    Map<String, RunValidationResult>? validationResults,
    ValidationMode? validationMode,
    InputMode? inputMode,
    GridPosition? selectedCell,
    bool clearSelection = false,
    Duration? elapsed,
    bool? paused,
    List<SessionSnapshot>? undoStack,
    List<SessionSnapshot>? redoStack,
  }) {
    return PuzzleSessionState(
      puzzle: puzzle,
      cells: cells ?? this.cells,
      validationResults: validationResults ?? this.validationResults,
      validationMode: validationMode ?? this.validationMode,
      inputMode: inputMode ?? this.inputMode,
      selectedCell: clearSelection ? null : selectedCell ?? this.selectedCell,
      elapsed: elapsed ?? this.elapsed,
      paused: paused ?? this.paused,
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
    );
  }
}
