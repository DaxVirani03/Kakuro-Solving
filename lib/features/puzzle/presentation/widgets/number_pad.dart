import 'package:flutter/material.dart';

import '../../application/puzzle_session_state.dart';

class NumberPad extends StatelessWidget {
  const NumberPad({
    super.key,
    required this.inputMode,
    required this.onDigitTap,
    required this.onEraseTap,
    required this.onModeChanged,
  });

  final InputMode inputMode;
  final ValueChanged<int> onDigitTap;
  final VoidCallback onEraseTap;
  final ValueChanged<InputMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        SegmentedButton<InputMode>(
          segments: const <ButtonSegment<InputMode>>[
            ButtonSegment<InputMode>(value: InputMode.value, label: Text('Value')),
            ButtonSegment<InputMode>(value: InputMode.pencil, label: Text('Pencil')),
            ButtonSegment<InputMode>(value: InputMode.comment, label: Text('Comment')),
          ],
          selected: <InputMode>{inputMode},
          onSelectionChanged: (Set<InputMode> value) => onModeChanged(value.first),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
            itemCount: 12,
            itemBuilder: (BuildContext context, int index) {
              if (index == 9) {
                return OutlinedButton(
                  onPressed: onEraseTap,
                  child: const Icon(Icons.backspace),
                );
              }
              if (index == 10) {
                return const SizedBox.shrink();
              }
              if (index == 11) {
                return const SizedBox.shrink();
              }
              final int digit = index + 1;
              return Padding(
                padding: const EdgeInsets.all(6),
                child: FilledButton(
                  onPressed: () => onDigitTap(digit),
                  child: Text('$digit'),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
