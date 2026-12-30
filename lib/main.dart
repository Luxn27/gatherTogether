
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const GatherTogetherApp());
}

class GatherTogetherApp extends StatelessWidget {
  const GatherTogetherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GatherTogether',
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}
