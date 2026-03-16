import 'package:flutter/foundation.dart';

@immutable
class PuzzleSummary {
  const PuzzleSummary({
    required this.puzzleId,
    required this.title,
    required this.lastOpened,
    required this.completed,
  });

  final String puzzleId;
  final String title;
  final DateTime lastOpened;
  final bool completed;
}
