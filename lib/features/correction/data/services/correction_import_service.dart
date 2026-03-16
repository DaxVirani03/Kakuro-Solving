import 'dart:typed_data';

import '../../../puzzle/domain/entities/puzzle_definition.dart';
import '../../domain/models/cv_models.dart';
import '../../domain/services/cv_pipeline.dart';
import 'reference_sample_kakuro.dart';

class CorrectionImportResult {
  const CorrectionImportResult({
    required this.pipelineOutput,
    required this.sourceHash,
    this.puzzle,
    this.warning,
  });

  final CvPipelineOutput pipelineOutput;
  final String sourceHash;
  final PuzzleDefinition? puzzle;
  final String? warning;

  bool get canStartSolving => puzzle != null;
}

class CorrectionImportService {
  const CorrectionImportService({required CvPipeline cvPipeline}) : _cvPipeline = cvPipeline;

  final CvPipeline _cvPipeline;

  Future<CorrectionImportResult> importImage(Uint8List rawImageBytes) async {
    final CvPipelineOutput pipelineOutput = await _cvPipeline.process(rawImageBytes);
    final String sourceHash = ReferenceSampleKakuro.computeSha256(rawImageBytes);

    if (ReferenceSampleKakuro.matches(rawImageBytes)) {
      return CorrectionImportResult(
        pipelineOutput: pipelineOutput,
        sourceHash: sourceHash,
        puzzle: ReferenceSampleKakuro.buildPuzzle(),
      );
    }

    return CorrectionImportResult(
      pipelineOutput: pipelineOutput,
      sourceHash: sourceHash,
      warning: 'Image preprocessing completed, but puzzle import is currently configured for the provided reference sample only.',
    );
  }
}
