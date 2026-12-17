import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/workout.dart';
import '../providers/workout_provider.dart';
import '../utils/numbers.dart';
import '../widgets/date_badge.dart';
import '../widgets/message_view.dart';
import '../widgets/undo_delete.dart';
import 'exercise_form_screen.dart';

/// One session: its exercises with their sets.
class SessionDetailScreen extends StatelessWidget {
  const SessionDetailScreen({super.key, required this.sessionId});

  final String sessionId;

  Future<void> _saveAsTemplate(
    BuildContext context,
    WorkoutSession session,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await context.read<WorkoutProvider>().saveAsTemplate(session);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Template "${session.title}" saved'
              : 'Could not save the template. Try again.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<WorkoutProvider>().findSession(sessionId);
    if (session == null) return const Scaffold(); // deleted: the screen closes

    return Scaffold(
      appBar: AppBar(
        title: Text(session.title),
        actions: [
          PopupMenuButton<String>(
            onSelected: (action) {
              if (action == 'template') {
                _saveAsTemplate(context, session);
              } else {
                deleteSessionWithUndo(context, session);
                Navigator.pop(context);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'template',
                enabled: session.exercises.isNotEmpty,
                child: const Text('Save as template'),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete session'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ExerciseFormScreen(sessionId: session.id),
          ),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add exercise'),
      ),
      body: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            leading: Hero(
              tag: session.id,
              child: DateBadge(date: session.date),
            ),
            title: Text(DateFormat('EEEE d MMMM yyyy').format(session.date)),
            subtitle: Text(
              '${plural(session.exercises.length, 'exercise')}, '
              '${plural(session.setCount, 'set')}',
            ),
          ),
          Expanded(
            child: session.exercises.isEmpty
                ? const MessageView(
                    icon: Icons.playlist_add,
                    title: 'No exercises yet',
                    message: 'Tap Add exercise to log your first sets.',
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    children: [
                      for (final (index, exercise) in session.exercises.indexed)
                        _ExerciseCard(
                          sessionId: session.id,
                          exercise: exercise,
                          index: index,
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.sessionId,
    required this.exercise,
    required this.index,
  });

  final String sessionId;
  final ExerciseEntry exercise;
  final int index;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ExerciseFormScreen(sessionId: sessionId, exercise: exercise),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(exercise.name, style: textTheme.titleMedium),
                  ),
                  IconButton(
                    tooltip: 'Delete ${exercise.name}',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => deleteExerciseWithUndo(
                      context,
                      sessionId,
                      exercise,
                      index,
                    ),
                  ),
                ],
              ),
              for (final (number, set) in exercise.sets.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 4, right: 12),
                  child: Row(
                    children: [
                      SizedBox(width: 56, child: Text('Set ${number + 1}')),
                      Expanded(child: Text(plural(set.reps, 'rep'))),
                      Text(
                        formatWeight(set.weight),
                        style: textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
