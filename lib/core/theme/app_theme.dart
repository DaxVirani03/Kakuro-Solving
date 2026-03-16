import 'package:flutter/material.dart';

class AppTheme {
  static const Color _brandBlue = Color(0xFF006D77);
  static const Color _successGreen = Color(0xFF2E7D32);
  static const Color _warningYellow = Color(0xFFF9A825);
  static const Color _errorRed = Color(0xFFC62828);

  static ThemeData get lightTheme {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: _brandBlue,
      brightness: Brightness.light,
      primary: _brandBlue,
      secondary: const Color(0xFF83C5BE),
      error: _errorRed,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF7F5F2),
      textTheme: Typography.blackCupertino,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
      extensions: const <ThemeExtension<dynamic>>[
        KakuroSemanticColors(
          correct: _successGreen,
          incomplete: _warningYellow,
          invalid: _errorRed,
          selected: Colors.blue,
        ),
      ],
    );
  }

  static ThemeData get darkTheme {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: _brandBlue,
      brightness: Brightness.dark,
      primary: const Color(0xFF4DD0E1),
      secondary: const Color(0xFF80CBC4),
      error: const Color(0xFFEF5350),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF111315),
      textTheme: Typography.whiteCupertino,
      extensions: const <ThemeExtension<dynamic>>[
        KakuroSemanticColors(
          correct: Color(0xFF81C784),
          incomplete: Color(0xFFFFD54F),
          invalid: Color(0xFFE57373),
          selected: Color(0xFF64B5F6),
        ),
      ],
    );
  }
}

@immutable
class KakuroSemanticColors extends ThemeExtension<KakuroSemanticColors> {
  const KakuroSemanticColors({
    required this.correct,
    required this.incomplete,
    required this.invalid,
    required this.selected,
  });

  final Color correct;
  final Color incomplete;
  final Color invalid;
  final Color selected;

  @override
  ThemeExtension<KakuroSemanticColors> copyWith({
    Color? correct,
    Color? incomplete,
    Color? invalid,
    Color? selected,
  }) {
    return KakuroSemanticColors(
      correct: correct ?? this.correct,
      incomplete: incomplete ?? this.incomplete,
      invalid: invalid ?? this.invalid,
      selected: selected ?? this.selected,
    );
  }

  @override
  ThemeExtension<KakuroSemanticColors> lerp(
    covariant ThemeExtension<KakuroSemanticColors>? other,
    double t,
  ) {
    if (other is! KakuroSemanticColors) {
      return this;
    }
    return KakuroSemanticColors(
      correct: Color.lerp(correct, other.correct, t) ?? correct,
      incomplete: Color.lerp(incomplete, other.incomplete, t) ?? incomplete,
      invalid: Color.lerp(invalid, other.invalid, t) ?? invalid,
      selected: Color.lerp(selected, other.selected, t) ?? selected,
    );
  }
}
