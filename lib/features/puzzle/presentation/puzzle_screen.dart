import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/providers.dart';
import '../application/puzzle_session_state.dart';
import '../domain/entities/cell.dart';
import '../domain/entities/grid_position.dart';
import '../domain/validation/validation_state.dart';
import 'widgets/kakuro_grid_widget.dart';
import 'widgets/number_pad.dart';

class PuzzleScreen extends ConsumerWidget {
  const PuzzleScreen({super.key});

  static const String routeName = '/puzzle';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(puzzleSessionProvider);
    final notifier = ref.read(puzzleSessionProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(state.puzzle.title),
        actions: <Widget>[
          IconButton(
            onPressed: notifier.undo,
            icon: const Icon(Icons.undo),
            tooltip: 'Undo',
          ),
          IconButton(
            onPressed: notifier.redo,
            icon: const Icon(Icons.redo),
            tooltip: 'Redo',
          ),
          PopupMenuButton<ValidationMode>(
            onSelected: notifier.setValidationMode,
            itemBuilder: (_) => const <PopupMenuEntry<ValidationMode>>[
              PopupMenuItem(value: ValidationMode.off, child: Text('Validation: Off')),
              PopupMenuItem(value: ValidationMode.soft, child: Text('Validation: Soft')),
              PopupMenuItem(value: ValidationMode.strict, child: Text('Validation: Strict')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool landscape = constraints.maxWidth > 700;
            final Widget grid = KakuroGridWidget(
              puzzle: state.puzzle,
              cells: state.cells,
              selected: state.selectedCell,
              onCellTap: (GridPosition pos) => notifier.selectCell(pos),
            );

            final Widget controls = _ControlsPanel(state: state);
            final Widget keypad = NumberPad(
              inputMode: state.inputMode,
              onDigitTap: (int digit) {
                if (state.inputMode == InputMode.pencil) {
                  notifier.toggleCandidate(digit);
                } else {
                  notifier.setCellValue(digit);
                }
              },
              onEraseTap: notifier.eraseSelected,
              onModeChanged: notifier.setInputMode,
            );

            if (landscape) {
              return Row(
                children: <Widget>[
                  Expanded(flex: 2, child: Padding(padding: const EdgeInsets.all(12), child: grid)),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: <Widget>[controls, const SizedBox(height: 12), Expanded(child: keypad)],
                      ),
                    ),
                  ),
                ],
              );
            }

            return Column(
              children: <Widget>[
                Expanded(flex: 2, child: Padding(padding: const EdgeInsets.all(12), child: grid)),
                controls,
                Expanded(child: Padding(padding: const EdgeInsets.all(12), child: keypad)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ControlsPanel extends StatelessWidget {
  const _ControlsPanel({required this.state});

  final PuzzleSessionState state;

  @override
  Widget build(BuildContext context) {
    final GridPosition? selected = state.selectedCell;
    final PuzzleCell? cell = selected == null ? null : state.cells[selected];
    String selectedText = 'No cell selected';
    if (cell is PlayableCell) {
      selectedText = 'Cell ${cell.position.key} value: ${cell.value ?? '-'}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: <Widget>[
          Expanded(child: Text('Time: ${state.elapsed.inMinutes.toString().padLeft(2, '0')}:${(state.elapsed.inSeconds % 60).toString().padLeft(2, '0')}')),
          Expanded(child: Text(selectedText)),
        ],
      ),
    );
  }
}
