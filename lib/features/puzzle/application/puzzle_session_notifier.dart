import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/cell.dart';
import '../domain/entities/grid_position.dart';
import '../domain/entities/puzzle_progress.dart';
import '../domain/repositories/puzzle_repository.dart';
import '../domain/services/validation_engine.dart';
import '../domain/validation/run_validation_result.dart';
import '../domain/validation/validation_state.dart';
import 'puzzle_session_state.dart';
import 'session_persistence_mapper.dart';

class PuzzleSessionNotifier extends StateNotifier<PuzzleSessionState> {
  PuzzleSessionNotifier({
    required PuzzleSessionState initial,
    required ValidationEngine validationEngine,
    required PuzzleRepository repository,
  })  : _validationEngine = validationEngine,
        _repository = repository,
        super(initial) {
    _startTicker();
  }

  final ValidationEngine _validationEngine;
  final PuzzleRepository _repository;
  Timer? _ticker;

  void selectCell(GridPosition position) {
    state = state.copyWith(selectedCell: position);
  }

  void setInputMode(InputMode mode) {
    state = state.copyWith(inputMode: mode);
  }

  void setValidationMode(ValidationMode mode) {
    state = state.copyWith(validationMode: mode);
    _rebuildValidationStates();
  }

  void setCellValue(int? value) {
    final GridPosition? selected = state.selectedCell;
    if (selected == null) {
      return;
    }
    final PuzzleCell? current = state.cells[selected];
    if (current is! PlayableCell || current.locked) {
      return;
    }

    _pushUndoSnapshot();
    final PlayableCell updated = current.copyWith(value: value, clearValue: value == null);
    final Map<GridPosition, PuzzleCell> nextCells =
        Map<GridPosition, PuzzleCell>.from(state.cells)..[selected] = updated;
    final Map<String, RunValidationResult> nextValidation =
        _validationEngine.validateIncremental(
      puzzle: state.puzzle,
      cells: nextCells,
      changedPosition: selected,
      current: state.validationResults,
    );

    state = state.copyWith(
      cells: _applyValidationToCells(nextCells, nextValidation),
      validationResults: nextValidation,
      redoStack: const <SessionSnapshot>[],
    );
    _autosave();
  }

  void toggleCandidate(int digit) {
    final GridPosition? selected = state.selectedCell;
    if (selected == null) {
      return;
    }
    final PuzzleCell? current = state.cells[selected];
    if (current is! PlayableCell || current.locked) {
      return;
    }

    _pushUndoSnapshot();
    final Set<int> nextNotes = Set<int>.from(current.candidateNotes);
    if (nextNotes.contains(digit)) {
      nextNotes.remove(digit);
    } else {
      nextNotes.add(digit);
    }
    final PlayableCell updated = current.copyWith(candidateNotes: nextNotes);
    final Map<GridPosition, PuzzleCell> nextCells =
        Map<GridPosition, PuzzleCell>.from(state.cells)..[selected] = updated;
    state = state.copyWith(cells: nextCells, redoStack: const <SessionSnapshot>[]);
    _autosave();
  }

  void eraseSelected() {
    setCellValue(null);
  }

  void undo() {
    if (state.undoStack.isEmpty) {
      return;
    }
    final SessionSnapshot previous = state.undoStack.last;
    final List<SessionSnapshot> nextUndo = List<SessionSnapshot>.from(state.undoStack)..removeLast();
    final SessionSnapshot currentSnapshot = SessionSnapshot(
      cells: state.cells,
      elapsed: state.elapsed,
      validationResults: state.validationResults,
    );
    state = state.copyWith(
      cells: previous.cells,
      elapsed: previous.elapsed,
      validationResults: previous.validationResults,
      undoStack: nextUndo,
      redoStack: List<SessionSnapshot>.from(state.redoStack)..add(currentSnapshot),
    );
    _autosave();
  }

  void redo() {
    if (state.redoStack.isEmpty) {
      return;
    }
    final SessionSnapshot next = state.redoStack.last;
    final List<SessionSnapshot> nextRedo = List<SessionSnapshot>.from(state.redoStack)..removeLast();
    _pushUndoSnapshot();
    state = state.copyWith(
      cells: next.cells,
      elapsed: next.elapsed,
      validationResults: next.validationResults,
      redoStack: nextRedo,
    );
    _autosave();
  }

  void setPaused(bool paused) {
    state = state.copyWith(paused: paused);
  }

  Map<GridPosition, PuzzleCell> _applyValidationToCells(
    Map<GridPosition, PuzzleCell> cells,
    Map<String, RunValidationResult> validations,
  ) {
    if (state.validationMode == ValidationMode.off) {
      return cells.map<GridPosition, PuzzleCell>((GridPosition key, PuzzleCell cell) {
        if (cell is PlayableCell) {
          return MapEntry<GridPosition, PuzzleCell>(
            key,
            cell.copyWith(validationState: ValidationState.neutral),
          );
        }
        return MapEntry<GridPosition, PuzzleCell>(key, cell);
      });
    }

    final Map<GridPosition, PuzzleCell> next = Map<GridPosition, PuzzleCell>.from(cells);
    for (final GridPosition position in state.puzzle.cells.keys) {
      final PuzzleCell? cell = next[position];
      if (cell is! PlayableCell) {
        continue;
      }
      final List<String> runIds = state.puzzle.runIdsByCell[position] ?? const <String>[];
      ValidationState target = ValidationState.correct;
      for (final String runId in runIds) {
        final RunValidationResult? result = validations[runId];
        if (result == null) {
          continue;
        }
        if (result.status == RunStatus.invalid) {
          target = ValidationState.invalid;
          break;
        }
        if (result.status == RunStatus.incomplete) {
          target = ValidationState.incomplete;
        }
      }
      next[position] = cell.copyWith(validationState: target);
    }
    return next;
  }

  void _rebuildValidationStates() {
    final Map<GridPosition, PuzzleCell> next =
        _applyValidationToCells(state.cells, state.validationResults);
    state = state.copyWith(cells: next);
  }

  void _pushUndoSnapshot() {
    final SessionSnapshot snapshot = SessionSnapshot(
      cells: Map<GridPosition, PuzzleCell>.from(state.cells),
      elapsed: state.elapsed,
      validationResults: Map<String, RunValidationResult>.from(state.validationResults),
    );
    state = state.copyWith(
      undoStack: List<SessionSnapshot>.from(state.undoStack)..add(snapshot),
    );
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!state.paused) {
        state = state.copyWith(elapsed: state.elapsed + const Duration(seconds: 1));
        _autosave();
      }
    });
  }

  void _autosave() {
    final PuzzleProgress progress = mapSessionToProgress(state);
    unawaited(_repository.saveProgress(progress));
    unawaited(
      _repository.upsertPuzzleMetadata(
        puzzleId: state.puzzle.id,
        title: state.puzzle.title,
        completed: _isPuzzleCompleted(state),
      ),
    );
  }

  bool _isPuzzleCompleted(PuzzleSessionState state) {
    return state.validationResults.values.every((RunValidationResult r) => r.status == RunStatus.valid);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
