import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() => runApp(const MyApp());

// Teal profond : assez de contraste pour du texte sur fond blanc
const accent = Color(0xFF00838F);

// Palette inspirée d'iOS : fond "grouped" gris clair, cartes blanches
ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: brightness,
  ).copyWith(
    primary: dark ? const Color(0xFF4FD1DB) : accent,
    onPrimary: dark ? Colors.black : Colors.white,
    surface: dark ? const Color(0xFF1C1C1E) : Colors.white,
    onSurface: dark ? Colors.white : Colors.black,
    onSurfaceVariant: dark ? const Color(0x99EBEBF5) : const Color(0x993C3C43),
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: dark ? Colors.black : const Color(0xFFF2F2F7),
    splashFactory: NoSplash.splashFactory, // pas d'onde Material : retour par échelle
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MiniShop',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: const HomeScreen(),
    );
  }
}
