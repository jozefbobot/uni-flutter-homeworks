import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'data/meal_preferences.dart';
import 'screens/tabs.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString(
      'lib/homeworks/10_meals_app/assets/fonts/OFL.txt',
    );
    yield LicenseEntryWithLineBreaks(['Lato'], license);
  });

  final preferences = await MealPreferences.open();
  runApp(MealsApp(preferences: preferences));
}

class MealsApp extends StatelessWidget {
  const MealsApp({super.key, required this.preferences});

  final MealPreferences preferences;

  @override
  Widget build(BuildContext context) {
    final latoTextTheme = GoogleFonts.latoTextTheme();
    final theme = ThemeData(
      useMaterial3: true,
      fontFamily: latoTextTheme.bodyMedium?.fontFamily,
      colorScheme: ColorScheme.fromSeed(
        brightness: Brightness.dark,
        seedColor: const Color.fromARGB(255, 131, 57, 0),
      ),
    );

    return MaterialApp(
      title: 'Meals App',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: TabsScreen(preferences: preferences),
    );
  }
}