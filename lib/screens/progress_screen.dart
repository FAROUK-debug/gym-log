import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/workout_provider.dart';
import '../utils/numbers.dart';
import '../widgets/message_view.dart';
import '../widgets/status_view.dart';
import 'exercise_progress_screen.dart';

/// Tab 2: every exercise ever done, with its best weight.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutProvider>();
    final names = provider.exerciseNames;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: StatusView(
        child: names.isEmpty
            ? const MessageView(
                icon: Icons.trending_up,
                title: 'No exercises yet',
                message: 'Your best weights appear here after a session.',
              )
            : ListView(
                children: [
                  for (final name in names)
                    ListTile(
                      leading: const Icon(Icons.emoji_events_outlined),
                      title: Text(name),
                      subtitle: Text(
                        'Best ${formatWeight(provider.bestEver(name)!.weight)}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ExerciseProgressScreen(name: name),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
