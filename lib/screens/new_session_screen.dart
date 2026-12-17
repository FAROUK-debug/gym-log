import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/workout.dart';
import '../providers/workout_provider.dart';
import 'session_detail_screen.dart';

/// Creates a session for a date, empty or from a template.
class NewSessionScreen extends StatefulWidget {
  const NewSessionScreen({super.key});

  @override
  State<NewSessionScreen> createState() => _NewSessionScreenState();
}

class _NewSessionScreenState extends State<NewSessionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController(text: 'Workout');
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  WorkoutTemplate? _template;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _chooseTemplate(WorkoutTemplate? template) => setState(() {
    _template = template;
    _title.text = template?.title ?? 'Workout';
  });

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final id = await context.read<WorkoutProvider>().createSession(
      _date,
      _title.text.trim(),
      template: _template,
    );
    if (!mounted) return;
    if (id == null) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not create the session. Try again.'),
        ),
      );
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => SessionDetailScreen(sessionId: id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final templates = context.watch<WorkoutProvider>().templates;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('New session')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (templates.isNotEmpty) ...[
              Text('Start from', style: textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Empty session'),
                    selected: _template == null,
                    onSelected: (_) => _chooseTemplate(null),
                  ),
                  for (final template in templates)
                    ChoiceChip(
                      label: Text(template.title),
                      selected: _template == template,
                      onSelected: (_) => _chooseTemplate(template),
                    ),
                ],
              ),
              const SizedBox(height: 24),
            ],
            TextFormField(
              controller: _title,
              maxLength: 30,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (text) => (text ?? '').trim().isEmpty
                  ? 'Give the session a name'
                  : null,
            ),
            const SizedBox(height: 8),
            Text('Date', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event_outlined),
              label: Text(DateFormat('EEEE d MMMM yyyy').format(_date)),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _create,
              child: const Text('Create session'),
            ),
          ],
        ),
      ),
    );
  }
}
