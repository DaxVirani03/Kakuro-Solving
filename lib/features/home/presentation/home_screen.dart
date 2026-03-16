import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../analytics/application/stats_provider.dart';
import '../../correction/presentation/correction_screen.dart';
import '../../puzzle/application/providers.dart';
import '../../puzzle/domain/entities/puzzle_stats.dart';
import '../../puzzle/presentation/puzzle_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const String routeName = '/';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String date = DateFormat.yMMMMd().format(DateTime.now());
    final statsAsync = ref.watch(statsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kakuro Solver'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Daily Practice - $date', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Text(
                'Import a puzzle image, correct detection quickly, and solve with strict Kakuro validation.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  ref.read(activePuzzleProvider.notifier).state = null;
                  Navigator.pushNamed(context, CorrectionScreen.routeName);
                },
                icon: const Icon(Icons.add_a_photo),
                label: const Text('Import Puzzle'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () {
                  ref.read(activePuzzleProvider.notifier).state = null;
                  Navigator.pushNamed(context, PuzzleScreen.routeName);
                },
                icon: const Icon(Icons.grid_on),
                label: const Text('Open Demo Puzzle'),
              ),
              const SizedBox(height: 24),
              _StatsCard(statsAsync: statsAsync),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.statsAsync});

  final AsyncValue<PuzzleStats> statsAsync;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: statsAsync.when(
          data: (stats) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Statistics Dashboard'),
              const SizedBox(height: 8),
              Text('Best Time: ${_best(stats.bestMillis)}'),
              Text('Current Streak: ${stats.streakDays} days'),
              Text('Average Errors: ${stats.averageErrors.toStringAsFixed(1)}'),
              Text('Completed: ${stats.completedCount}'),
            ],
          ),
          loading: () => const SizedBox(
            height: 80,
            child: Center(child: CircularProgressIndicator.adaptive()),
          ),
          error: (_, __) => const Text('Statistics unavailable.'),
        ),
      ),
    );
  }

  String _best(int? millis) {
    if (millis == null) {
      return '--:--';
    }
    final Duration duration = Duration(milliseconds: millis);
    return '${duration.inMinutes.toString().padLeft(2, '0')}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}';
  }
}
