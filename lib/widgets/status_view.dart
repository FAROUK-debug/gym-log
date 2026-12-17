import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/workout_provider.dart';
import 'message_view.dart';

/// Shows the loading or the error state, or [child] once the data is ready.
class StatusView extends StatelessWidget {
  const StatusView({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutProvider>();

    return switch (provider.status) {
      LoadStatus.loading => const Center(child: CircularProgressIndicator()),
      LoadStatus.error => MessageView(
        icon: Icons.error_outline,
        title: 'Could not read your workouts',
        message: 'The data saved on this phone could not be opened.',
        action: FilledButton(
          onPressed: provider.load,
          child: const Text('Retry'),
        ),
      ),
      LoadStatus.ready => child,
    };
  }
}
