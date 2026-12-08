import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const DearlyApp());
}

class DearlyApp extends StatelessWidget {
  const DearlyApp({super.key});

  static const red = Color(0xFF8B0000);
  static const cream = Color(0xFFFBF7F4);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dearly',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: red, primary: red),
        scaffoldBackgroundColor: cream,
        appBarTheme: const AppBarTheme(
          backgroundColor: red,
          foregroundColor: Colors.white,
        ),
        cardTheme: const CardThemeData(color: Colors.white, elevation: 1),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
