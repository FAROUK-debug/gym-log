import 'package:flutter/foundation.dart';

import '../models/workout.dart';
import '../services/storage_service.dart';
import '../utils/numbers.dart';

enum LoadStatus { loading, ready, error }

/// Holds the sessions and the templates, and computes the progress.
class WorkoutProvider extends ChangeNotifier {
  WorkoutProvider(this._storage);

  final StorageService _storage;

  LoadStatus _status = LoadStatus.loading;
  List<WorkoutSession> _sessions = [];
  List<WorkoutTemplate> _templates = [];

  LoadStatus get status => _status;
  List<WorkoutTemplate> get templates => _templates;

  Future<void> load() async {
    _status = LoadStatus.loading;
    notifyListeners();
    try {
      _sessions = await _storage.loadSessions();
      _templates = await _storage.loadTemplates();
      _status = LoadStatus.ready;
    } catch (e) {
      debugPrint('Could not load the data: $e');
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  // ---- Sessions ----

  /// Newest first.
  List<WorkoutSession> get sessions => [..._sessions]
    ..sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });

  /// Null when the session has been deleted.
  WorkoutSession? findSession(String id) {
    for (final session in _sessions) {
      if (session.id == id) return session;
    }
    return null;
  }

  /// Creates a session, empty or copied from [template]. Returns its id, or
  /// null if it could not be saved.
  Future<String?> createSession(
    DateTime date,
    String title, {
    WorkoutTemplate? template,
  }) async {
    final session = WorkoutSession(
      id: newId(),
      date: date,
      title: title,
      exercises: [
        for (final e in template?.exercises ?? <ExerciseEntry>[])
          ExerciseEntry(id: newId(), name: e.name, sets: e.sets),
      ],
    );
    return await saveSession(session) ? session.id : null;
  }

  /// Adds the session, or replaces the one with the same id.
  Future<bool> saveSession(WorkoutSession session) => _commit(
    sessions: [
      for (final s in _sessions)
        if (s.id != session.id) s,
      session,
    ],
  );

  Future<bool> deleteSession(String id) =>
      _commit(sessions: _sessions.where((s) => s.id != id).toList());

  // ---- Exercises of a session ----

  /// Replaces the exercise with the same id, or inserts it at [index]
  /// (at the end when [index] is null).
  Future<bool> saveExercise(
    String sessionId,
    ExerciseEntry exercise, {
    int? index,
  }) async {
    final session = findSession(sessionId);
    if (session == null) return false;
    final exercises = [...session.exercises];
    final old = exercises.indexWhere((e) => e.id == exercise.id);
    if (old >= 0) {
      exercises[old] = exercise;
    } else {
      exercises.insert(index ?? exercises.length, exercise);
    }
    return saveSession(session.copyWith(exercises: exercises));
  }

  Future<bool> deleteExercise(String sessionId, String exerciseId) async {
    final session = findSession(sessionId);
    if (session == null) return false;
    return saveSession(
      session.copyWith(
        exercises: session.exercises.where((e) => e.id != exerciseId).toList(),
      ),
    );
  }

  // ---- Progress ----

  /// "Squat", " squat " and "SQUAT" are the same exercise.
  static String _key(String name) => name.trim().toLowerCase();

  /// Every exercise ever done, in alphabetical order, as last written.
  List<String> get exerciseNames {
    final names = <String, String>{};
    for (final session in sessions) {
      for (final exercise in session.exercises) {
        names.putIfAbsent(_key(exercise.name), () => exercise.name.trim());
      }
    }
    return names.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  /// The best weight of [name] in each session, oldest first.
  List<ProgressPoint> history(String name) {
    final points = <ProgressPoint>[];
    for (final session in sessions.reversed) {
      final matching = session.exercises.where(
        (e) => _key(e.name) == _key(name),
      );
      if (matching.isEmpty) continue;
      final best = matching.map((e) => e.bestWeight).reduce(_max);
      points.add((date: session.date, weight: best));
    }
    return points;
  }

  /// The best weight ever for [name], and the first day it was lifted.
  ProgressPoint? bestEver(String name) {
    ProgressPoint? best;
    for (final point in history(name)) {
      if (best == null || point.weight > best.weight) best = point;
    }
    return best;
  }

  static double _max(double a, double b) => a > b ? a : b;

  // ---- Templates ----

  Future<bool> saveAsTemplate(WorkoutSession session) => _commit(
    templates: [
      ..._templates,
      WorkoutTemplate(
        id: newId(),
        title: session.title,
        exercises: session.exercises,
      ),
    ],
  );

  Future<bool> deleteTemplate(String id) =>
      _commit(templates: _templates.where((t) => t.id != id).toList());

  // ---- Saving ----

  /// Shows the new lists at once, and goes back if they cannot be saved.
  Future<bool> _commit({
    List<WorkoutSession>? sessions,
    List<WorkoutTemplate>? templates,
  }) async {
    final oldSessions = _sessions;
    final oldTemplates = _templates;
    _sessions = sessions ?? _sessions;
    _templates = templates ?? _templates;
    notifyListeners();

    var saved = false;
    try {
      saved =
          (sessions == null || await _storage.saveSessions(sessions)) &&
          (templates == null || await _storage.saveTemplates(templates));
    } catch (e) {
      debugPrint('Could not save: $e');
    }
    if (!saved) {
      _sessions = oldSessions;
      _templates = oldTemplates;
      notifyListeners();
    }
    return saved;
  }
}
