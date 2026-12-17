import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/workout.dart';
import '../providers/workout_provider.dart';
import '../utils/numbers.dart';

/// Adds an exercise to a session, or edits [exercise] when it is given.
class ExerciseFormScreen extends StatefulWidget {
  const ExerciseFormScreen({super.key, required this.sessionId, this.exercise});

  final String sessionId;
  final ExerciseEntry? exercise;

  @override
  State<ExerciseFormScreen> createState() => _ExerciseFormScreenState();
}

/// The two text fields of one set.
class _SetFields {
  _SetFields(String reps, String weight)
    : reps = TextEditingController(text: reps),
      weight = TextEditingController(text: weight);

  final TextEditingController reps;
  final TextEditingController weight;
  final key = UniqueKey();

  void dispose() {
    reps.dispose();
    weight.dispose();
  }
}

class _ExerciseFormScreenState extends State<ExerciseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final List<_SetFields> _sets = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final exercise = widget.exercise;
    _name.text = exercise?.name ?? '';
    for (final set in exercise?.sets ?? <SetEntry>[]) {
      _sets.add(
        _SetFields('${set.reps}', formatWeight(set.weight).split(' ')[0]),
      );
    }
    if (_sets.isEmpty) _sets.add(_SetFields('', ''));
    _name.addListener(() => setState(() {})); // to filter the suggestions
  }

  @override
  void dispose() {
    _name.dispose();
    for (final set in _sets) {
      set.dispose();
    }
    super.dispose();
  }

  /// A new set starts with the values of the last one: often the same.
  void _addSet() => setState(
    () => _sets.add(_SetFields(_sets.last.reps.text, _sets.last.weight.text)),
  );

  void _removeSet(_SetFields set) => setState(() {
    _sets.remove(set);
    set.dispose();
  });

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final saved = await context.read<WorkoutProvider>().saveExercise(
      widget.sessionId,
      ExerciseEntry(
        id: widget.exercise?.id ?? newId(),
        name: _name.text.trim(),
        sets: [
          for (final set in _sets)
            SetEntry(
              reps: parseReps(set.reps.text)!,
              weight: parseWeight(set.weight.text)!,
            ),
        ],
      ),
    );
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context);
    } else {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save the exercise. Try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final typed = _name.text.trim().toLowerCase();
    final suggestions = context
        .watch<WorkoutProvider>()
        .exerciseNames
        .where(
          (n) => n.toLowerCase().contains(typed) && n.toLowerCase() != typed,
        )
        .take(6);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exercise == null ? 'Add exercise' : 'Edit exercise'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              autofocus: widget.exercise == null,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Exercise'),
              validator: (text) =>
                  (text ?? '').trim().isEmpty ? 'Name the exercise' : null,
            ),
            if (suggestions.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final name in suggestions)
                    ActionChip(
                      label: Text(name),
                      onPressed: () => _name.text = name,
                    ),
                ],
              ),
            const SizedBox(height: 24),
            Text('Sets', style: textTheme.titleSmall),
            const SizedBox(height: 12),
            for (final (index, set) in _sets.indexed)
              Padding(
                key: set.key,
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 48,
                      height: 56,
                      child: Center(child: Text('${index + 1}')),
                    ),
                    Expanded(
                      child: TextFormField(
                        controller: set.reps,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Reps'),
                        validator: validateReps,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: set.weight,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Weight',
                          suffixText: 'kg',
                        ),
                        validator: validateWeight,
                      ),
                    ),
                    SizedBox(
                      height: 56,
                      child: IconButton(
                        tooltip: 'Remove set ${index + 1}',
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: _sets.length > 1
                            ? () => _removeSet(set)
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _addSet,
                icon: const Icon(Icons.add),
                label: const Text('Add set'),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: const Text('Save exercise'),
            ),
          ],
        ),
      ),
    );
  }
}
