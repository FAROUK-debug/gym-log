# GymLog

A workout log: record each training session and follow your progress on each exercise.
It works offline, and all the data stays on the phone.

Flutter mini-project, GLSI 3, subject 10.

| Sessions | A session | Progress of an exercise |
|---|---|---|
| ![Sessions](docs/sessions.jpg) | ![A session](docs/session.jpg) | ![Progress](docs/progress.jpg) |

## Features

- Create a session for a date, empty or from a template ("Leg day")
- Add, edit and delete exercises and their sets (reps and weight), with Undo
- Validation: reps and weight must be positive numbers
- The best weight ever for each exercise
- A chart of the best weight per session over time
- Light and dark themes

## Run the app

You need Flutter 3.50 or newer.

```bash
flutter pub get
flutter run
```

Run the tests with `flutter test`. GitHub Actions runs them on each push and builds the APK.
The APK is on the [Releases](../../releases) page.

## Structure

```
lib/
  models/      WorkoutSession > ExerciseEntry > SetEntry, WorkoutTemplate
  services/    StorageService: reads and writes shared_preferences
  providers/   WorkoutProvider (sessions, templates, progress), SettingsProvider
  screens/     sessions, new session, session detail, exercise form, progress, settings
  widgets/     date badge, progress chart, loading and error states, undo
  utils/       read and format reps and weights
```

A screen calls a provider, the provider changes its data and calls the service to save it,
then `notifyListeners()` redraws the screens that watch it.
The data is nested: a session holds its exercises, and an exercise holds its sets.
It is saved as one JSON list.

## Packages

| Package | Use |
|---|---|
| `provider` | state management |
| `shared_preferences` | local storage (JSON) |
| `intl` | dates and weights |

The chart is drawn with `CustomPainter`, so no chart package is needed.
