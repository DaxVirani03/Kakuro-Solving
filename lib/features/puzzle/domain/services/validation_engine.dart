import '../entities/cell.dart';
import '../entities/grid_position.dart';
import '../entities/puzzle_definition.dart';
import '../entities/run_definition.dart';
import '../validation/run_validation_result.dart';

class ValidationEngine {
  const ValidationEngine();

  RunValidationResult validateRun({
    required RunDefinition run,
    required PuzzleDefinition puzzle,
    required Map<GridPosition, PuzzleCell> cells,
  }) {
    final List<int> values = <int>[];
    int filledCount = 0;
    for (final GridPosition position in run.cells) {
      final PuzzleCell? cell = cells[position];
      if (cell is PlayableCell && cell.value != null) {
        values.add(cell.value!);
        filledCount += 1;
      }
    }

    final int currentSum = values.fold<int>(0, (int acc, int value) => acc + value);
    final bool hasDuplicate = values.length != values.toSet().length;
    final bool hasOverflow = currentSum > run.sum;
    final int remainingSlots = run.cells.length - filledCount;

    final Set<int> used = values.toSet();
    final List<int> available = <int>[
      for (int i = 1; i <= 9; i++) if (!used.contains(i)) i,
    ];

    final bool impossibleBySlots = remainingSlots > available.length;
    final int minRemaining = _sumSmallest(available, remainingSlots);
    final int maxRemaining = _sumLargest(available, remainingSlots);
    final bool impossibleByRange =
        (currentSum + minRemaining > run.sum) || (currentSum + maxRemaining < run.sum);
    final bool isImpossible = impossibleBySlots || impossibleByRange;

    if (hasDuplicate) {
      return RunValidationResult(
        runId: run.id,
        status: RunStatus.invalid,
        currentSum: currentSum,
        targetSum: run.sum,
        filledCount: filledCount,
        totalCount: run.cells.length,
        hasDuplicate: true,
        message: 'Duplicate digits in run.',
      );
    }

    if (hasOverflow) {
      return RunValidationResult(
        runId: run.id,
        status: RunStatus.invalid,
        currentSum: currentSum,
        targetSum: run.sum,
        filledCount: filledCount,
        totalCount: run.cells.length,
        hasOverflow: true,
        message: 'Run sum exceeds clue value.',
      );
    }

    if (isImpossible) {
      return RunValidationResult(
        runId: run.id,
        status: RunStatus.invalid,
        currentSum: currentSum,
        targetSum: run.sum,
        filledCount: filledCount,
        totalCount: run.cells.length,
        isImpossible: true,
        message: 'No valid completion exists for this run.',
      );
    }

    if (filledCount == run.cells.length) {
      final bool exact = currentSum == run.sum;
      return RunValidationResult(
        runId: run.id,
        status: exact ? RunStatus.valid : RunStatus.invalid,
        currentSum: currentSum,
        targetSum: run.sum,
        filledCount: filledCount,
        totalCount: run.cells.length,
        message: exact ? null : 'Run completed with incorrect sum.',
      );
    }

    return RunValidationResult(
      runId: run.id,
      status: RunStatus.incomplete,
      currentSum: currentSum,
      targetSum: run.sum,
      filledCount: filledCount,
      totalCount: run.cells.length,
    );
  }

  Map<String, RunValidationResult> validateAll({
    required PuzzleDefinition puzzle,
    required Map<GridPosition, PuzzleCell> cells,
  }) {
    final Map<String, RunValidationResult> results = <String, RunValidationResult>{};
    for (final RunDefinition run in puzzle.runs.values) {
      results[run.id] = validateRun(run: run, puzzle: puzzle, cells: cells);
    }
    return results;
  }

  Map<String, RunValidationResult> validateIncremental({
    required PuzzleDefinition puzzle,
    required Map<GridPosition, PuzzleCell> cells,
    required GridPosition changedPosition,
    required Map<String, RunValidationResult> current,
  }) {
    final Map<String, RunValidationResult> next = Map<String, RunValidationResult>.from(current);
    final List<String> impactedRunIds =
        puzzle.runIdsByCell[changedPosition] ?? const <String>[];
    for (final String runId in impactedRunIds) {
      final RunDefinition? run = puzzle.runs[runId];
      if (run == null) {
        continue;
      }
      next[runId] = validateRun(run: run, puzzle: puzzle, cells: cells);
    }
    return next;
  }

  int _sumSmallest(List<int> values, int count) {
    if (count <= 0) {
      return 0;
    }
    if (count > values.length) {
      return 1 << 30;
    }
    final List<int> sorted = List<int>.from(values)..sort();
    return sorted.take(count).fold<int>(0, (int acc, int value) => acc + value);
  }

  int _sumLargest(List<int> values, int count) {
    if (count <= 0) {
      return 0;
    }
    if (count > values.length) {
      return -1;
    }
    final List<int> sorted = List<int>.from(values)..sort((int a, int b) => b.compareTo(a));
    return sorted.take(count).fold<int>(0, (int acc, int value) => acc + value);
  }
}
