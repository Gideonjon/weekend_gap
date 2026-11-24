import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

const baseBlue = Color(0xFF0052FF);

void main() => runApp(const WeekendGapApp());

class WeekendGapApp extends StatelessWidget {
  const WeekendGapApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: baseBlue,
      brightness: Brightness.dark,
    ).copyWith(primary: baseBlue, surface: const Color(0xFF0A0B0D));
    return MaterialApp(
      title: 'Weekend Gap',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFF0A0B0D),
      ),
      home: const HomeScreen(),
    );
  }
}
