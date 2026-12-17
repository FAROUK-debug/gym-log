import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/settings_provider.dart';
import 'providers/workout_provider.dart';
import 'screens/home_screen.dart';
import 'services/storage_service.dart';

/// Gym-mat green.
const seedColor = Color(0xFF2B6A55);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  final settings = SettingsProvider(storage);
  await settings.load(); // before runApp, so the app opens in the right theme

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => WorkoutProvider(storage)..load()),
      ],
      child: const GymLogApp(),
    ),
  );
}

class GymLogApp extends StatelessWidget {
  const GymLogApp({super.key});

  ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GymLog',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: context.watch<SettingsProvider>().themeMode,
      home: const HomeScreen(),
    );
  }
}
