import 'package:flutter/material.dart';

import 'screens/cadastro_screen.dart';

void main() {
  runApp(const CafeQuintalApp());
}

class CafeQuintalApp extends StatelessWidget {
  const CafeQuintalApp({super.key});

  @override
  Widget build(BuildContext context) {
    const cafe = Color(0xFF6D4C41);
    const creme = Color(0xFFFFF7ED);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Café Quintal',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: cafe,
          primary: cafe,
          secondary: const Color(0xFFB9805A),
          surface: creme,
        ),
        scaffoldBackgroundColor: const Color(0xFFF3E7D7),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFE8D7C4)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: cafe, width: 1.4),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFB3261E), width: 1.2),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFB3261E), width: 1.4),
          ),
        ),
      ),
      home: const CadastroScreen(),
    );
  }
}
