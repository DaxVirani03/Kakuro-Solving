import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../../../puzzle/domain/entities/cell.dart';
import '../../../puzzle/domain/entities/grid_position.dart';
import '../../../puzzle/domain/entities/puzzle_definition.dart';
import '../../../puzzle/domain/services/puzzle_definition_builder.dart';
import '../../domain/models/cv_models.dart';

const String _sampleImageHash = 'BECFC631C3F8642134A8C77ACDAB62E553C611A395002297902DAA7713697E5C';
const int _sampleImageWidth = 1150;
const int _sampleImageHeight = 1386;
const List<double> _verticalGridLines = <double>[
  14 / _sampleImageWidth,
  126 / _sampleImageWidth,
  238 / _sampleImageWidth,
  350 / _sampleImageWidth,
  462 / _sampleImageWidth,
  574 / _sampleImageWidth,
  686 / _sampleImageWidth,
  798 / _sampleImageWidth,
  910 / _sampleImageWidth,
  1022 / _sampleImageWidth,
  1135 / _sampleImageWidth,
];
const List<double> _horizontalGridLines = <double>[
  12 / _sampleImageHeight,
  126 / _sampleImageHeight,
  237 / _sampleImageHeight,
  352 / _sampleImageHeight,
  464 / _sampleImageHeight,
  578 / _sampleImageHeight,
  691 / _sampleImageHeight,
  804 / _sampleImageHeight,
  918 / _sampleImageHeight,
  1030 / _sampleImageHeight,
  1145 / _sampleImageHeight,
  1256 / _sampleImageHeight,
  1370 / _sampleImageHeight,
];
const List<String> _layout = <String>[
  'BBCCBBCCCB',
  'BCPPCCPPPC',
  'BCPPPPPPPP',
  'CPPPPPCPPP',
  'CPPPCCPPBB',
  'CPPCPPPPCC',
  'CPPCPPPCPP',
  'BBCPPPPCPP',
  'BCCPPCCPPP',
  'CPPPCPPPPP',
  'CPPPPPPPPB',
  'BCPPPBCPPB',
];

class ReferenceSampleKakuro {
  const ReferenceSampleKakuro._();

  static bool matches(Uint8List bytes) => computeSha256(bytes) == _sampleImageHash;

  static String computeSha256(Uint8List bytes) => sha256.convert(bytes).toString().toUpperCase();

  static List<CvGridLine> gridLines() {
    return <CvGridLine>[
      for (final double x in _verticalGridLines)
        CvGridLine(x1: x, y1: 0, x2: x, y2: 1),
      for (final double y in _horizontalGridLines)
        CvGridLine(x1: 0, y1: y, x2: 1, y2: y),
    ];
  }

  static const List<OcrClue> clues = <OcrClue>[
    OcrClue(row: 0, column: 2, down: 29, confidence: 0.99),
    OcrClue(row: 0, column: 3, down: 30, confidence: 0.99),
    OcrClue(row: 0, column: 6, down: 8, confidence: 0.99),
    OcrClue(row: 0, column: 7, down: 31, confidence: 0.99),
    OcrClue(row: 0, column: 8, down: 6, confidence: 0.99),
    OcrClue(row: 1, column: 1, across: 7, confidence: 0.99),
    OcrClue(row: 1, column: 4, down: 17, confidence: 0.99),
    OcrClue(row: 1, column: 5, across: 12, down: 5, confidence: 0.99),
    OcrClue(row: 1, column: 9, down: 4, confidence: 0.99),
    OcrClue(row: 2, column: 1, across: 41, down: 24, confidence: 0.99),
    OcrClue(row: 3, column: 0, across: 30, confidence: 0.99),
    OcrClue(row: 3, column: 6, across: 8, down: 12, confidence: 0.99),
    OcrClue(row: 4, column: 0, across: 13, confidence: 0.99),
    OcrClue(row: 4, column: 4, down: 11, confidence: 0.99),
    OcrClue(row: 4, column: 5, across: 11, down: 8, confidence: 0.99),
    OcrClue(row: 5, column: 0, across: 17, confidence: 0.99),
    OcrClue(row: 5, column: 3, across: 13, confidence: 0.99),
    OcrClue(row: 5, column: 8, down: 38, confidence: 0.99),
    OcrClue(row: 5, column: 9, down: 13, confidence: 0.99),
    OcrClue(row: 6, column: 0, across: 16, confidence: 0.99),
    OcrClue(row: 6, column: 3, across: 7, down: 30, confidence: 0.99),
    OcrClue(row: 6, column: 7, across: 16, confidence: 0.99),
    OcrClue(row: 7, column: 2, across: 13, confidence: 0.99),
    OcrClue(row: 7, column: 7, across: 11, down: 16, confidence: 0.99),
    OcrClue(row: 8, column: 1, down: 8, confidence: 0.99),
    OcrClue(row: 8, column: 2, across: 5, down: 11, confidence: 0.99),
    OcrClue(row: 8, column: 5, down: 16, confidence: 0.99),
    OcrClue(row: 8, column: 6, across: 18, down: 14, confidence: 0.99),
    OcrClue(row: 9, column: 0, across: 11, confidence: 0.99),
    OcrClue(row: 9, column: 4, across: 25, down: 5, confidence: 0.99),
    OcrClue(row: 10, column: 0, across: 43, confidence: 0.99),
    OcrClue(row: 11, column: 1, across: 9, confidence: 0.99),
    OcrClue(row: 11, column: 6, across: 10, confidence: 0.99),
  ];

  static PuzzleDefinition buildPuzzle() {
    final Map<GridPosition, OcrClue> cluesByPosition = <GridPosition, OcrClue>{
      for (final OcrClue clue in clues) GridPosition(clue.row, clue.column): clue,
    };
    final Map<GridPosition, PuzzleCell> cells = <GridPosition, PuzzleCell>{};

    for (int row = 0; row < _layout.length; row += 1) {
      final String line = _layout[row];
      for (int column = 0; column < line.length; column += 1) {
        final GridPosition position = GridPosition(row, column);
        switch (line[column]) {
          case 'P':
            cells[position] = PlayableCell(position: position);
            break;
          case 'C':
            final OcrClue? clue = cluesByPosition[position];
            cells[position] = ClueCell(
              position: position,
              acrossSum: clue?.across,
              downSum: clue?.down,
            );
            break;
          case 'B':
            cells[position] = BlockCell(position: position);
            break;
          default:
            throw StateError('Unknown layout marker ${line[column]} at $row,$column');
        }
      }
    }

    return PuzzleDefinitionBuilder.build(
      id: 'imported-reference-kakuro',
      title: 'Imported Kakuro',
      width: 10,
      height: 12,
      cells: cells,
    );
  }
}
