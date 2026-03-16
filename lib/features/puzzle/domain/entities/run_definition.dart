import 'package:flutter/foundation.dart';

import 'grid_position.dart';

enum RunOrientation { across, down }

@immutable
class RunDefinition {
  const RunDefinition({
    required this.id,
    required this.orientation,
    required this.sum,
    required this.cells,
  });

  final String id;
  final RunOrientation orientation;
  final int sum;
  final List<GridPosition> cells;
}
