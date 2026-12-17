import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/workout.dart';
import '../providers/workout_provider.dart';
import '../utils/numbers.dart';
import '../widgets/date_badge.dart';
import '../widgets/message_view.dart';
import '../widgets/status_view.dart';
import '../widgets/undo_delete.dart';
import 'session_detail_screen.dart';

/// Tab 1: every session, newest first.
class SessionsScreen extends StatelessWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sessions = context.watch<WorkoutProvider>().sessions;

    return Scaffold(
      appBar: AppBar(title: const Text('Sessions')),
      body: StatusView(
        child: sessions.isEmpty
            ? const MessageView(
                icon: Icons.fitness_center,
                title: 'No sessions yet',
                message: 'Tap New session after your next workout.',
              )
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 96), // room for the FAB
                itemCount: sessions.length,
                itemBuilder: (_, index) => _SessionTile(sessions[index]),
              ),
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile(this.session);

  final WorkoutSession session;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey(session.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) => deleteSessionWithUndo(context, session),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Hero(
          tag: session.id,
          child: DateBadge(date: session.date),
        ),
        title: Text(session.title),
        subtitle: Text(
          '${DateFormat('EEEE').format(session.date)}, '
          '${plural(session.exercises.length, 'exercise')}, '
          '${plural(session.setCount, 'set')}',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SessionDetailScreen(sessionId: session.id),
          ),
        ),
      ),
    );
  }
}
