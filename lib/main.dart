import 'package:material_ui/material_ui.dart';

import 'src/time_calculator_screen.dart';

void main() {
  runApp(const TimeCalculatorApp());
}

class TimeCalculatorApp extends StatelessWidget {
  const TimeCalculatorApp({super.key});

  static const Color _seedColor = Color(0xFF0F766E);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora de Tempo',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.dark,
        ),
      ),
      home: const TimeCalculatorScreen(),
    );
  }
}
