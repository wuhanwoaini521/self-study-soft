import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static const _ink = Color(0xFF203228);
  static const _mint = Color(0xFF8ED9A8);
  static const _sage = Color(0xFFB9E3C6);
  static const _leaf = Color(0xFF4FA36A);
  static const _moss = Color(0xFF6FBF84);
  static const _paper = Color(0xFFF4FBEF);
  static const _foam = Color(0xFFE3F6E8);
  static const _lime = Color(0xFFD4F1CC);

  static ThemeData light() {
    const shadow = Color(0xFF1A2B20);
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: _leaf,
          brightness: Brightness.light,
        ).copyWith(
          primary: _leaf,
          secondary: _moss,
          tertiary: _mint,
          surface: _paper,
          onSurface: _ink,
          outline: _ink,
        );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFDFF4E5),
      fontFamily: 'Courier New',
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: _ink,
        displayColor: _ink,
        fontFamily: 'Courier New',
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF4FBEF),
        foregroundColor: _ink,
        centerTitle: false,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: Border(bottom: BorderSide(color: _ink, width: 4)),
        titleTextStyle: TextStyle(
          fontFamily: 'Courier New',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: _ink,
          letterSpacing: 1.2,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: _paper,
        margin: EdgeInsets.zero,
        shadowColor: shadow,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: _ink, width: 4),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: _ink,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontFamily: 'Courier New',
          fontWeight: FontWeight.w700,
        ),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: _mint, width: 3),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: _sage,
        selectedIconTheme: const IconThemeData(color: _ink),
        unselectedIconTheme: const IconThemeData(color: _ink),
        selectedLabelTextStyle: const TextStyle(
          color: _ink,
          fontWeight: FontWeight.w700,
          fontFamily: 'Courier New',
        ),
        unselectedLabelTextStyle: const TextStyle(
          color: _ink,
          fontWeight: FontWeight.w600,
          fontFamily: 'Courier New',
        ),
        indicatorColor: _lime,
        indicatorShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: _ink, width: 3),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: _sage,
        indicatorColor: _lime,
        indicatorShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: _ink, width: 3),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return const IconThemeData(color: _ink);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            color: _ink,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            fontFamily: 'Courier New',
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _leaf,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
            side: BorderSide(color: _ink, width: 3),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Courier New',
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _ink,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
            side: BorderSide(color: _ink, width: 3),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Courier New',
            fontWeight: FontWeight.w700,
          ),
          backgroundColor: _mint,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: _foam,
        selectedColor: _lime,
        side: const BorderSide(color: _ink, width: 3),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        labelStyle: const TextStyle(
          color: _ink,
          fontFamily: 'Courier New',
          fontWeight: FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return _leaf;
          return _paper;
        }),
        checkColor: WidgetStateProperty.all(Colors.white),
        side: const BorderSide(color: _ink, width: 3),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        labelStyle: TextStyle(
          color: _ink,
          fontFamily: 'Courier New',
          fontWeight: FontWeight.w700,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: _ink, width: 3),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: _leaf, width: 3),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: _paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: _ink, width: 4),
        ),
      ),
      listTileTheme: const ListTileThemeData(iconColor: _leaf, textColor: _ink),
    );
  }
}
