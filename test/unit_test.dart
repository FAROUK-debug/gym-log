import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gym_log/models/workout.dart';
import 'package:gym_log/providers/workout_provider.dart';
import 'package:gym_log/services/storage_service.dart';
import 'package:gym_log/utils/numbers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A storage that is full: nothing can be saved.
class FullStorage extends StorageService {
  @override
  Future<bool> saveSessions(List<WorkoutSession> sessions) async => false;
}

ExerciseEntry squat(List<double> weights, {String name = 'Squat'}) =>
    ExerciseEntry(
      id: newId(),
      name: name,
      sets: [for (final w in weights) SetEntry(reps: 5, weight: w)],
    );

void main() {
  group('numbers', () {
    test('reads reps and weights', () {
      expect(parseReps(' 12 '), 12);
      expect(parseWeight('62,5'), 62.5);
      expect(parseWeight('100'), 100);
    });

    test('refuses what is not positive', () {
      for (final text in ['', '0', '-5', '1.5', 'abc', '1000']) {
        expect(parseReps(text), isNull, reason: '"$text"');
      }
      for (final text in ['', '0', '-5', 'abc', '1.255', '1000']) {
        expect(parseWeight(text), isNull, reason: '"$text"');
      }
    });

    test('shows weights without useless decimals', () {
      expect(formatWeight(60), '60 kg');
      expect(formatWeight(62.5), '62.5 kg');
      expect(plural(1, 'set'), '1 set');
      expect(plural(3, 'set'), '3 sets');
    });
  });

  test('a session is the same after toJson and fromJson', () {
    final before = WorkoutSession(
      id: '1',
      date: DateTime(2026, 12, 5),
      title: 'Leg day',
      exercises: [
        squat([60, 62.5]),
      ],
    );
    // Through real JSON text, like the storage does.
    final after = WorkoutSession.fromJson(jsonDecode(jsonEncode(before)));
    expect(after.date, before.date);
    expect(after.exercises.single.sets.last.weight, 62.5);
    expect(after.setCount, 2);
  });

  group('WorkoutProvider', () {
    late WorkoutProvider provider;

    Future<WorkoutProvider> create([StorageService? storage]) async {
      final provider = WorkoutProvider(storage ?? StorageService());
      await provider.load();
      return provider;
    }

    Future<String> session(DateTime date, List<ExerciseEntry> exercises) async {
      final id = (await provider.createSession(date, 'Workout'))!;
      for (final e in exercises) {
        await provider.saveExercise(id, e);
      }
      return id;
    }

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      provider = await create();
    });

    test('lists sessions newest first', () async {
      await session(DateTime(2026, 12, 1), []);
      await session(DateTime(2026, 12, 8), []);
      expect(provider.sessions.map((s) => s.date.day), [8, 1]);
    });

    test('finds the best weight ever and its history', () async {
      await session(DateTime(2026, 12, 1), [
        squat([60, 70]),
      ]);
      await session(DateTime(2026, 12, 8), [
        squat([80, 75], name: ' squat '),
      ]);
      await session(DateTime(2026, 12, 15), [
        squat([80]),
      ]);

      expect(provider.exerciseNames, ['Squat']); // one name, not two
      expect(provider.history('SQUAT').map((p) => p.weight), [70, 80, 80]);
      final best = provider.bestEver('Squat')!;
      expect(best.weight, 80);
      expect(best.date, DateTime(2026, 12, 8)); // the first time
    });

    test('edits an exercise in place and puts a deleted one back', () async {
      final id = await session(DateTime(2026, 12, 1), [
        squat([60], name: 'A'),
        squat([60], name: 'B'),
        squat([60], name: 'C'),
      ]);
      final b = provider.findSession(id)!.exercises[1];

      await provider.saveExercise(id, squat([90], name: 'B2'));
      await provider.deleteExercise(id, b.id);
      await provider.saveExercise(id, b, index: 1); // Undo
      expect(provider.findSession(id)!.exercises.map((e) => e.name), [
        'A',
        'B',
        'C',
        'B2',
      ]);
    });

    test('starts a session from a template with new ids', () async {
      final id = await session(DateTime(2026, 12, 1), [
        squat([60, 60]),
      ]);
      await provider.saveAsTemplate(provider.findSession(id)!);
      final copyId = await provider.createSession(
        DateTime(2026, 12, 8),
        'Leg day',
        template: provider.templates.single,
      );

      final original = provider.findSession(id)!.exercises.single;
      final copy = provider.findSession(copyId!)!.exercises.single;
      expect(copy.sets.length, 2);
      expect(copy.id, isNot(original.id));
    });

    test('keeps everything after a restart', () async {
      final id = await session(DateTime(2026, 12, 1), [
        squat([60]),
      ]);
      await provider.saveAsTemplate(provider.findSession(id)!);

      final restarted = await create();
      expect(restarted.sessions.single.exercises.single.name, 'Squat');
      expect(restarted.templates, hasLength(1));
    });

    test('goes back to the old list when saving fails', () async {
      provider = await create(FullStorage());
      expect(await provider.createSession(DateTime(2026, 12, 1), 'A'), isNull);
      expect(provider.sessions, isEmpty);
    });

    test('reports an error when the saved data is damaged', () async {
      SharedPreferences.setMockInitialValues({'sessions': '[{"id": 1}]'});
      expect((await create()).status, LoadStatus.error);
    });
  });
}
