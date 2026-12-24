import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const violet = Color(0xFF7B2FF7);
const blue = Color(0xFF1E6BFF);
const gold = Color(0xFFF5B82E);

ThemeData appTheme(Brightness b) {
  final dark = b == Brightness.dark;
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: violet,
      brightness: b,
      secondary: blue,
      tertiary: gold,
      surface: dark ? const Color(0xFF0D0B1F) : const Color(0xFFF7F6FD),
    ),
  );
}

final themeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);
