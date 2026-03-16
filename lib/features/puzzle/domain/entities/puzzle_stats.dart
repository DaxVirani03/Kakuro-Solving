import 'package:flutter/foundation.dart';

@immutable
class PuzzleStats {
  const PuzzleStats({
    required this.bestMillis,
    required this.streakDays,
    required this.averageErrors,
    required this.completedCount,
  });

  final int? bestMillis;
  final int streakDays;
  final double averageErrors;
  final int completedCount;
}
