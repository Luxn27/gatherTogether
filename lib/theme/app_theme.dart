
import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFFF5F7F1);
  static const Color sage = Color(0xFF91B89A);
  static const Color forest = Color(0xFF34483B);
  static const Color cream = Color(0xFFF6E8D5);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: sage,
      primary: forest,
      surface: Colors.white,
    ),
    fontFamily: 'Roboto',
  );
}
