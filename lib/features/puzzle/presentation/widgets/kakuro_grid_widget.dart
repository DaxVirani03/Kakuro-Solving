import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/cell.dart';
import '../../domain/entities/grid_position.dart';
import '../../domain/entities/puzzle_definition.dart';
import '../../domain/validation/validation_state.dart';

class KakuroGridWidget extends StatelessWidget {
  const KakuroGridWidget({
    super.key,
    required this.puzzle,
    required this.cells,
    required this.selected,
    required this.onCellTap,
  });

  final PuzzleDefinition puzzle;
  final Map<GridPosition, PuzzleCell> cells;
  final GridPosition? selected;
  final ValueChanged<GridPosition> onCellTap;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: puzzle.width / puzzle.height,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: puzzle.width,
        ),
        itemCount: puzzle.width * puzzle.height,
        itemBuilder: (BuildContext context, int index) {
          final int row = index ~/ puzzle.width;
          final int col = index % puzzle.width;
          final GridPosition position = GridPosition(row, col);
          final PuzzleCell cell = cells[position]!;
          return _CellTile(
            cell: cell,
            selected: selected == position,
            onTap: () => onCellTap(position),
          );
        },
      ),
    );
  }
}

class _CellTile extends StatelessWidget {
  const _CellTile({required this.cell, required this.selected, required this.onTap});

  final PuzzleCell cell;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final semantic = Theme.of(context).extension<KakuroSemanticColors>();
    final BorderSide borderSide = BorderSide(color: Theme.of(context).colorScheme.outlineVariant);

    if (cell is BlockCell) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.black87,
          border: Border.fromBorderSide(borderSide),
        ),
      );
    }

    if (cell is ClueCell) {
      final ClueCell clue = cell as ClueCell;
      return InkWell(
        onTap: onTap,
        child: CustomPaint(
          painter: _ClueCellPainter(clue: clue, borderColor: borderSide.color),
          child: const SizedBox.expand(),
        ),
      );
    }

    final PlayableCell playable = cell as PlayableCell;
    Color background = Theme.of(context).colorScheme.surface;
    if (playable.validationState == ValidationState.correct) {
      background = semantic?.correct.withValues(alpha: 0.18) ?? background;
    } else if (playable.validationState == ValidationState.incomplete) {
      background = semantic?.incomplete.withValues(alpha: 0.18) ?? background;
    } else if (playable.validationState == ValidationState.invalid) {
      background = semantic?.invalid.withValues(alpha: 0.18) ?? background;
    }
    if (selected) {
      background = semantic?.selected.withValues(alpha: 0.2) ?? background;
    }

    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: background,
          border: Border.fromBorderSide(borderSide),
        ),
        child: Center(
          child: playable.value != null
              ? Text(
                  '${playable.value}',
                  style: Theme.of(context).textTheme.titleLarge,
                )
              : Text(
                      (() {
                        final List<int> notes = playable.candidateNotes.toList()..sort();
                        return notes.join(' ');
                      })(),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
        ),
      ),
    );
  }
}

class _ClueCellPainter extends CustomPainter {
  const _ClueCellPainter({required this.clue, required this.borderColor});

  final ClueCell clue;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint border = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final Paint fill = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    canvas.drawRect(Offset.zero & size, fill);
    canvas.drawRect(Offset.zero & size, border);
    canvas.drawLine(Offset(0, size.height), Offset(size.width, 0), border);

    final TextPainter downPainter = TextPainter(
      text: TextSpan(
        text: clue.downSum?.toString() ?? '',
        style: const TextStyle(color: Colors.white, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width / 2);

    final TextPainter acrossPainter = TextPainter(
      text: TextSpan(
        text: clue.acrossSum?.toString() ?? '',
        style: const TextStyle(color: Colors.white, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width / 2);

    downPainter.paint(canvas, const Offset(4, 2));
    acrossPainter.paint(canvas, Offset(size.width - acrossPainter.width - 4, size.height - acrossPainter.height - 2));
  }

  @override
  bool shouldRepaint(covariant _ClueCellPainter oldDelegate) => oldDelegate.clue != clue;
}
