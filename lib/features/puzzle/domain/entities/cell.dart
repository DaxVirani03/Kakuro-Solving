import 'package:flutter/foundation.dart';

import '../validation/validation_state.dart';
import 'grid_position.dart';

enum HighlightState { none, selected, related }

@immutable
sealed class PuzzleCell {
  const PuzzleCell({required this.position});

  final GridPosition position;
}

@immutable
class PlayableCell extends PuzzleCell {
  const PlayableCell({
    required super.position,
    this.value,
    this.candidateNotes = const <int>{},
    this.userComment,
    this.validationState = ValidationState.neutral,
    this.highlightState = HighlightState.none,
    this.locked = false,
  });

  final int? value;
  final Set<int> candidateNotes;
  final String? userComment;
  final ValidationState validationState;
  final HighlightState highlightState;
  final bool locked;

  PlayableCell copyWith({
    int? value,
    bool clearValue = false,
    Set<int>? candidateNotes,
    String? userComment,
    ValidationState? validationState,
    HighlightState? highlightState,
    bool? locked,
  }) {
    return PlayableCell(
      position: position,
      value: clearValue ? null : value ?? this.value,
      candidateNotes: candidateNotes ?? this.candidateNotes,
      userComment: userComment ?? this.userComment,
      validationState: validationState ?? this.validationState,
      highlightState: highlightState ?? this.highlightState,
      locked: locked ?? this.locked,
    );
  }
}

@immutable
class ClueCell extends PuzzleCell {
  const ClueCell({
    required super.position,
    this.acrossSum,
    this.downSum,
    this.userComment,
  });

  final int? acrossSum;
  final int? downSum;
  final String? userComment;
}

@immutable
class BlockCell extends PuzzleCell {
  const BlockCell({required super.position});
}
