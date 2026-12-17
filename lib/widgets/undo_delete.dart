import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/workout.dart';
import '../providers/workout_provider.dart';

/// Deletes the session and shows a message with an "Undo" button.
Future<void> deleteSessionWithUndo(
  BuildContext context,
  WorkoutSession session,
) async {
  // Read before the await: the widget may be gone after it.
  final provider = context.read<WorkoutProvider>();
  final messenger = ScaffoldMessenger.of(context);
  final deleted = await provider.deleteSession(session.id);
  _showResult(
    messenger,
    deleted,
    'Session deleted',
    () => provider.saveSession(session),
  );
}

/// Deletes the exercise and shows a message with an "Undo" button.
Future<void> deleteExerciseWithUndo(
  BuildContext context,
  String sessionId,
  ExerciseEntry exercise,
  int index,
) async {
  final provider = context.read<WorkoutProvider>();
  final messenger = ScaffoldMessenger.of(context);
  final deleted = await provider.deleteExercise(sessionId, exercise.id);
  _showResult(
    messenger,
    deleted,
    'Exercise deleted',
    () => provider.saveExercise(sessionId, exercise, index: index),
  );
}

void _showResult(
  ScaffoldMessengerState messenger,
  bool deleted,
  String message,
  VoidCallback undo,
) {
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    deleted
        ? SnackBar(
            content: Text(message),
            persist: false, // close by itself even with an action
            action: SnackBarAction(label: 'Undo', onPressed: undo),
          )
        : const SnackBar(content: Text('Could not delete. Try again.')),
  );
}
