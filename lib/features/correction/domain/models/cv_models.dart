import 'package:flutter/foundation.dart';

@immutable
class OcrClue {
  const OcrClue({
    required this.row,
    required this.column,
    this.across,
    this.down,
    required this.confidence,
  });

  final int row;
  final int column;
  final int? across;
  final int? down;
  final double confidence;
}

@immutable
class CvGridLine {
  const CvGridLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
  });

  final double x1;
  final double y1;
  final double x2;
  final double y2;
}

@immutable
class CvPipelineOutput {
  const CvPipelineOutput({
    required this.processedImage,
    required this.gridLines,
    required this.clues,
    required this.confidence,
    required this.imageWidth,
    required this.imageHeight,
  });

  final Uint8List processedImage;
  final List<CvGridLine> gridLines;
  final List<OcrClue> clues;
  final double confidence;
  final int imageWidth;
  final int imageHeight;
}
