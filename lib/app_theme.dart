import 'package:flutter/material.dart';

class LedgerColors {
  // Main colors
  static const Color navy = Color(0xFF0F1B2E);
  static const Color navyDark = Color(0xFF0A1628);
  static const Color brass = Color(0xFFC9A24B);
  static const Color brassLight = Color(0xFFF5E6B8);
  static const Color brassDim = Color(0xFFB8943C);

  // Background colors
  static const Color paper = Color(0xFFF8F6F0);
  static const Color paperDark = Color(0xFF1A1A1A);
  static const Color surfaceDark = Color(0xFF2D2D2D);

  // Ink colors
  static const Color inkFaint = Color(0xFF9E9E9E);

  // Status colors
  static const Color ledgerGreen = Color(0xFF2E7D32);
  static const Color ledgerRust = Color(0xFFB84A2E);

  // Font family
  static const String displayFont = 'Georgia';
}

// Light theme
ThemeData buildLightTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: LedgerColors.navy,
      secondary: LedgerColors.brass,
      surface: LedgerColors.paper,
      background: LedgerColors.paper,
    ),
    scaffoldBackgroundColor: LedgerColors.paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: LedgerColors.paper,
      foregroundColor: LedgerColors.navy,
      elevation: 0,
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 2,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontFamily: LedgerColors.displayFont,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: TextStyle(
        fontFamily: LedgerColors.displayFont,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

// Dark theme
ThemeData buildDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: LedgerColors.brass,
      secondary: LedgerColors.brass,
      surface: LedgerColors.paperDark,
      background: LedgerColors.paperDark,
    ),
    scaffoldBackgroundColor: LedgerColors.paperDark,
    appBarTheme: const AppBarTheme(
      backgroundColor: LedgerColors.paperDark,
      foregroundColor: LedgerColors.brass,
      elevation: 0,
    ),
    cardTheme: const CardThemeData(
      color: LedgerColors.surfaceDark,
      elevation: 2,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontFamily: LedgerColors.displayFont,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: TextStyle(
        fontFamily: LedgerColors.displayFont,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

// Custom painter for dashed lines
class DashedLinePainter extends CustomPainter {
  final Color color;

  const DashedLinePainter({this.color = Colors.white24});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const dashWidth = 6;
    const dashSpace = 4;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + dashWidth, 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}