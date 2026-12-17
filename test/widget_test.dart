import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gym_log/main.dart';
import 'package:gym_log/providers/settings_provider.dart';
import 'package:gym_log/providers/workout_provider.dart';
import 'package:gym_log/services/storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Starts the app with [saved] already in the phone storage.
Future<void> startApp(
  WidgetTester tester, [
  Map<String, Object> saved = const {},
]) async {
  SharedPreferences.setMockInitialValues(saved);
  final storage = StorageService();
  final settings = SettingsProvider(storage);
  await settings.load();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => WorkoutProvider(storage)..load()),
      ],
      child: const GymLogApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Two sessions with a bench press: 60 kg, then 70 kg.
String savedSessions() => jsonEncode([
  for (final (day, weight) in [(1, 60), (8, 70)])
    {
      'id': 's$day',
      'date': '2026-12-0$day',
      'title': 'Push day',
      'exercises': [
        {
          'id': 'e$day',
          'name': 'Bench press',
          'sets': [
            {'reps': 8, 'weight': weight},
          ],
        },
      ],
    },
]);

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('create a session and log an exercise', (tester) async {
    await startApp(tester);
    expect(find.text('No sessions yet'), findsOneWidget);

    await tapText(tester, 'New session');
    await tapText(tester, 'Create session');
    expect(find.text('No exercises yet'), findsOneWidget);

    await tapText(tester, 'Add exercise');
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Deadlift');
    await tester.enterText(fields.at(1), '5');
    await tester.enterText(fields.at(2), '-20');
    await tapText(tester, 'Save exercise');
    expect(find.text('More than 0'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(2), '100');
    await tapText(tester, 'Add set'); // copies 5 x 100
    await tapText(tester, 'Save exercise');
    expect(find.text('Deadlift'), findsOneWidget);
    expect(find.text('100 kg'), findsNWidgets(2));
    expect(find.text('1 exercise, 2 sets'), findsOneWidget);
  });

  testWidgets('show the best weight and the chart', (tester) async {
    await startApp(tester, {'sessions': savedSessions()});
    await tapText(tester, 'Progress');
    expect(find.text('Best 70 kg'), findsOneWidget);

    await tapText(tester, 'Bench press');
    expect(find.text('Best weight per session'), findsOneWidget);
    expect(find.text('70 kg'), findsNWidgets(2)); // the best, and its row
  });

  testWidgets('delete an exercise, then undo', (tester) async {
    await startApp(tester, {'sessions': savedSessions()});
    await tester.tap(find.text('Push day').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete Bench press'));
    await tester.pumpAndSettle();
    expect(find.text('No exercises yet'), findsOneWidget);

    await tapText(tester, 'Undo');
    expect(find.text('Bench press'), findsOneWidget);
  });

  testWidgets('save a template and start a session from it', (tester) async {
    await startApp(tester, {'sessions': savedSessions()});
    await tester.tap(find.text('Push day').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tapText(tester, 'Save as template');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tapText(tester, 'New session');
    await tapText(tester, 'Push day'); // the template chip
    await tapText(tester, 'Create session');
    expect(find.text('Bench press'), findsOneWidget);
    expect(find.text('70 kg'), findsOneWidget);
  });

  testWidgets('swipe a session away, then undo', (tester) async {
    await startApp(tester, {'sessions': savedSessions()});
    await tester.drag(find.text('Push day').first, const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Push day'), findsOneWidget);

    await tapText(tester, 'Undo');
    expect(find.text('Push day'), findsNWidgets(2));
  });

  testWidgets('show an error and a Retry button', (tester) async {
    await startApp(tester, {'sessions': 'not json'});
    expect(find.text('Could not read your workouts'), findsOneWidget);
    expect(find.text('New session'), findsNothing); // would erase the old data

    SharedPreferences.setMockInitialValues({'sessions': savedSessions()});
    await tapText(tester, 'Retry');
    expect(find.text('Push day'), findsNWidgets(2));
  });
}
