import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/workout_provider.dart';
import '../utils/numbers.dart';
import '../widgets/progress_chart.dart';

/// The progress of one exercise: best ever, chart and every session.
class ExerciseProgressScreen extends StatelessWidget {
  const ExerciseProgressScreen({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutProvider>();
    final points = provider.history(name);
    final best = provider.bestEver(name);
    if (best == null) return const Scaffold(); // no session left with it

    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Best ever', style: theme.textTheme.titleSmall),
          Text(formatWeight(best.weight), style: theme.textTheme.displayMedium),
          Text('on ${DateFormat('d MMMM yyyy').format(best.date)}'),
          const SizedBox(height: 32),
          Text('Best weight per session', style: theme.textTheme.titleSmall),
          const SizedBox(height: 16),
          if (points.length >= 2)
            ProgressChart(points: points)
          else
            const Text('Log this exercise in two sessions to see a chart.'),
          const SizedBox(height: 24),
          for (final point in points.reversed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                point == best ? Icons.emoji_events : Icons.event_outlined,
                color: point == best ? theme.colorScheme.primary : null,
              ),
              title: Text(DateFormat('EEEE d MMMM yyyy').format(point.date)),
              subtitle: point == best ? const Text('Best ever') : null,
              trailing: Text(
                formatWeight(point.weight),
                style: theme.textTheme.titleMedium,
              ),
            ),
        ],
      ),
    );
  }
}
