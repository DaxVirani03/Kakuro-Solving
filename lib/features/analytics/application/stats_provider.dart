import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../puzzle/application/providers.dart';
import '../../puzzle/domain/entities/puzzle_stats.dart';

final statsProvider = FutureProvider<PuzzleStats>((Ref ref) async {
  final repo = ref.watch(puzzleRepositoryProvider);
  return repo.loadStats();
});
