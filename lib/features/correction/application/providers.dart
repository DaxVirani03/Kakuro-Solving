import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/services/basic_cv_pipeline.dart';
import '../data/services/correction_import_service.dart';
import '../domain/services/cv_pipeline.dart';

final cvPipelineProvider = Provider<CvPipeline>((_) => const BasicCvPipeline());

final correctionImportServiceProvider = Provider<CorrectionImportService>((Ref ref) {
  return CorrectionImportService(cvPipeline: ref.watch(cvPipelineProvider));
});
