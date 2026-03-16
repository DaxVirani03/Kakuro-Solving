import 'package:flutter/foundation.dart';

enum RunStatus {
  valid,
  incomplete,
  invalid,
}

@immutable
class RunValidationResult {
  const RunValidationResult({
    required this.runId,
    required this.status,
    required this.currentSum,
    required this.targetSum,
    required this.filledCount,
    required this.totalCount,
    this.hasDuplicate = false,
    this.hasOverflow = false,
    this.isImpossible = false,
    this.message,
  });

  final String runId;
  final RunStatus status;
  final int currentSum;
  final int targetSum;
  final int filledCount;
  final int totalCount;
  final bool hasDuplicate;
  final bool hasOverflow;
  final bool isImpossible;
  final String? message;

  bool get isComplete => filledCount == totalCount;
}
