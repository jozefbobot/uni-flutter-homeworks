import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/satellite_provider.dart';
import 'screens/location_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => SatelliteProvider()..restoreSaved(),
      child: const EarthRewindApp(),
    ),
  );
}

class EarthRewindApp extends StatelessWidget {
  const EarthRewindApp({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF101A20);
    const accent = Color(0xFFC4EE9C);
    final colors =
        ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
        ).copyWith(
          primary: accent,
          onPrimary: const Color(0xFF192A14),
          surface: background,
          surfaceContainerLow: const Color(0xFF19272F),
          surfaceContainer: const Color(0xFF21333D),
          primaryContainer: const Color(0xFF2E4436),
          onSurface: const Color(0xFFF0F4EF),
          onSurfaceVariant: const Color(0xFFBAC9CA),
          outlineVariant: const Color(0xFF3B4D53),
        );

    return MaterialApp(
      title: 'Earth Rewind',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colors,
        scaffoldBackgroundColor: background,
        appBarTheme: const AppBarTheme(backgroundColor: background),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: colors.surfaceContainerLow,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      home: const LocationScreen(),
    );
  }
}
