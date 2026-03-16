import 'package:flutter/foundation.dart';

@immutable
class PuzzleProgress {
  const PuzzleProgress({
    required this.puzzleId,
    required this.cellValues,
    required this.candidateNotes,
    required this.comments,
    required this.elapsedMillis,
    required this.updatedAt,
  });

  final String puzzleId;
  final Map<String, int?> cellValues;
  final Map<String, List<int>> candidateNotes;
  final Map<String, String> comments;
  final int elapsedMillis;
  final DateTime updatedAt;

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'puzzleId': puzzleId,
      'cellValues': cellValues,
      'candidateNotes': candidateNotes,
      'comments': comments,
      'elapsedMillis': elapsedMillis,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory PuzzleProgress.fromMap(Map<String, Object?> map) {
    return PuzzleProgress(
      puzzleId: map['puzzleId']! as String,
      cellValues: Map<String, int?>.from(map['cellValues']! as Map<String, Object?>),
      candidateNotes: (map['candidateNotes']! as Map<String, Object?>).map<String, List<int>>(
        (String key, Object? value) =>
            MapEntry<String, List<int>>(key, List<int>.from(value! as List<Object?>)),
      ),
      comments: Map<String, String>.from(map['comments']! as Map<String, Object?>),
      elapsedMillis: map['elapsedMillis']! as int,
      updatedAt: DateTime.parse(map['updatedAt']! as String),
    );
  }
}
