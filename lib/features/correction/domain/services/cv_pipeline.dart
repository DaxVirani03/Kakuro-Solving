import 'dart:typed_data';

import '../models/cv_models.dart';

abstract class CvPipeline {
  Future<CvPipelineOutput> process(Uint8List rawImageBytes);
}
