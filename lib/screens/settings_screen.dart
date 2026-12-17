import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/workout_provider.dart';
import '../utils/numbers.dart';

/// Tab 3: the theme and the templates.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final workouts = context.watch<WorkoutProvider>();
    final titleStyle = Theme.of(context).textTheme.titleSmall;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Text('Theme', style: titleStyle),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('System')),
                ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (modes) => settings.setThemeMode(modes.first),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 4),
            child: Text('Templates', style: titleStyle),
          ),
          if (workouts.templates.isEmpty)
            const ListTile(
              title: Text('No templates yet'),
              subtitle: Text(
                'Open a session, then choose Save as template in its menu.',
              ),
            ),
          for (final template in workouts.templates)
            ListTile(
              leading: const Icon(Icons.bookmark_outline),
              title: Text(template.title),
              subtitle: Text(plural(template.exercises.length, 'exercise')),
              trailing: IconButton(
                tooltip: 'Delete template ${template.title}',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => workouts.deleteTemplate(template.id),
              ),
            ),
        ],
      ),
    );
  }
}
