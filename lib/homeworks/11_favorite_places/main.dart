import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screens/places.dart';

void main() {
  runApp(const ProviderScope(child: FavoritePlacesApp()));
}

class FavoritePlacesApp extends StatelessWidget {
  const FavoritePlacesApp({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF383142);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6606F7),
      brightness: Brightness.dark,
      surface: background,
    );

    return MaterialApp(
      title: 'Favorite Places',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: colorScheme),
      home: const PlacesScreen(),
    );
  }
}
