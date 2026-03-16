import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/correction/presentation/correction_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/puzzle/presentation/puzzle_screen.dart';

class KakuroSolverApp extends StatelessWidget {
  const KakuroSolverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kakuro Solver',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routes: <String, WidgetBuilder>{
        HomeScreen.routeName: (_) => const HomeScreen(),
        CorrectionScreen.routeName: (_) => const CorrectionScreen(),
        PuzzleScreen.routeName: (_) => const PuzzleScreen(),
      },
      initialRoute: HomeScreen.routeName,
    );
  }
}
