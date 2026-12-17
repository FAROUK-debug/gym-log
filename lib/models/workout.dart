/// One set: a number of repetitions at a weight, in kg.
class SetEntry {
  const SetEntry({required this.reps, required this.weight});

  final int reps;
  final double weight;

  factory SetEntry.fromJson(Map<String, dynamic> json) => SetEntry(
    reps: json['reps'] as int,
    weight: (json['weight'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {'reps': reps, 'weight': weight};
}

/// One exercise done in a session, with its sets.
class ExerciseEntry {
  const ExerciseEntry({
    required this.id,
    required this.name,
    required this.sets,
  });

  final String id;
  final String name;
  final List<SetEntry> sets;

  double get bestWeight =>
      sets.fold(0, (best, set) => set.weight > best ? set.weight : best);

  factory ExerciseEntry.fromJson(Map<String, dynamic> json) => ExerciseEntry(
    id: json['id'] as String,
    name: json['name'] as String,
    sets: [for (final set in json['sets'] as List) SetEntry.fromJson(set)],
  );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'sets': sets};
}

/// A training session on one day.
class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.date,
    required this.title,
    this.exercises = const [],
  });

  final String id;

  /// The day of the session, without a time.
  final DateTime date;
  final String title;
  final List<ExerciseEntry> exercises;

  int get setCount => exercises.fold(0, (sum, e) => sum + e.sets.length);

  WorkoutSession copyWith({List<ExerciseEntry>? exercises}) => WorkoutSession(
    id: id,
    date: date,
    title: title,
    exercises: exercises ?? this.exercises,
  );

  factory WorkoutSession.fromJson(Map<String, dynamic> json) => WorkoutSession(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    title: json['title'] as String,
    exercises: [
      for (final e in json['exercises'] as List) ExerciseEntry.fromJson(e),
    ],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String().substring(0, 10),
    'title': title,
    'exercises': exercises,
  };
}

/// A session to start from, like "Leg day": its exercises and sets are copied.
class WorkoutTemplate {
  const WorkoutTemplate({
    required this.id,
    required this.title,
    required this.exercises,
  });

  final String id;
  final String title;
  final List<ExerciseEntry> exercises;

  factory WorkoutTemplate.fromJson(Map<String, dynamic> json) =>
      WorkoutTemplate(
        id: json['id'] as String,
        title: json['title'] as String,
        exercises: [
          for (final e in json['exercises'] as List) ExerciseEntry.fromJson(e),
        ],
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'exercises': exercises,
  };
}

/// The best weight of one exercise in one session.
typedef ProgressPoint = ({DateTime date, double weight});
