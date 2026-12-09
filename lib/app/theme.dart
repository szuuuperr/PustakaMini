import 'package:flutter/material.dart';

/// Palet warna aplikasi PustakaMini untuk tema terang dan gelap.
class AppPalette {
  const AppPalette({
    required this.bg,
    required this.card,
    required this.line,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.onAccent,
  });

  final Color bg;
  final Color card;
  final Color line;
  final Color ink;
  final Color muted;
  final Color accent;
  final Color onAccent;
}

const lightPalette = AppPalette(
  bg: Color(0xFFF3ECDF),
  card: Color(0xFFFAF5EA),
  line: Color(0xFFD4C7B0),
  ink: Color(0xFF261D14),
  muted: Color(0xFF6A5B49),
  accent: Color(0xFF8A3324),
  onAccent: Color(0xFFFAF5EA),
);

const darkPalette = AppPalette(
  bg: Color(0xFF1C1713),
  card: Color(0xFF26201A),
  line: Color(0xFF3A3128),
  ink: Color(0xFFEFE6D6),
  muted: Color(0xFFB3A38D),
  accent: Color(0xFFE08A6D),
  onAccent: Color(0xFF1C1713),
);

/// Membangun [ThemeData] berdasarkan [AppPalette] dan [Brightness] yang dipilih.
ThemeData buildTheme(AppPalette p, Brightness b) {
  TextStyle serif(double size) => TextStyle(
    fontFamily: 'Fraunces',
    fontWeight: FontWeight.w600,
    fontSize: size,
    height: 1.1,
    color: p.ink,
  );

  final base = ThemeData(
    brightness: b,
    useMaterial3: true,
    fontFamily: 'SourceSans3',
  );
  final underline = UnderlineInputBorder(borderSide: BorderSide(color: p.ink));
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(4));

  return base.copyWith(
    scaffoldBackgroundColor: p.bg,
    colorScheme: ColorScheme(
      brightness: b,
      primary: p.accent,
      onPrimary: p.onAccent,
      secondary: p.accent,
      onSecondary: p.onAccent,
      error: p.accent,
      onError: p.onAccent,
      surface: p.bg,
      onSurface: p.ink,
      onSurfaceVariant: p.muted,
      outline: p.line,
      surfaceContainerLow: p.card,
    ),
    textTheme: base.textTheme
        .apply(bodyColor: p.ink, displayColor: p.ink)
        .copyWith(
          headlineLarge: serif(36),
          headlineMedium: serif(26),
          titleMedium: serif(19),
          bodyLarge: TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 16,
            height: 1.4,
            color: p.ink,
          ),
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    dividerTheme: DividerThemeData(color: p.line, space: 1, thickness: 1),
    inputDecorationTheme: InputDecorationTheme(
      border: underline,
      enabledBorder: underline,
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: p.accent, width: 2),
      ),
      labelStyle: TextStyle(color: p.muted, letterSpacing: 1.2),
      floatingLabelBehavior: FloatingLabelBehavior.always,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: shape,
        foregroundColor: p.ink,
        side: BorderSide(color: p.ink),
      ),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: p.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      width: 300,
      shape: Border(right: BorderSide(color: p.line)),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: p.ink,
      unselectedLabelColor: p.muted,
      indicatorColor: p.accent,
      indicatorSize: TabBarIndicatorSize.tab,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(color: p.accent, width: 2),
      ),
      dividerColor: p.line,
      dividerHeight: 1,
      labelStyle: const TextStyle(
        fontFamily: 'SourceSans3',
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
      unselectedLabelStyle: const TextStyle(
        fontFamily: 'SourceSans3',
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: p.accent,
      foregroundColor: p.onAccent,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: shape,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? p.onAccent : p.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? p.accent : p.card,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? p.accent : p.line,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(shape),
        side: WidgetStatePropertyAll(BorderSide(color: p.line)),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? p.accent
              : Colors.transparent,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? p.onAccent : p.ink,
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: BorderSide(color: p.line),
      ),
      titleTextStyle: serif(22),
      contentTextStyle: TextStyle(
        fontFamily: 'SourceSans3',
        fontSize: 16,
        height: 1.4,
        color: p.ink,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.ink,
      contentTextStyle: TextStyle(
        fontFamily: 'SourceSans3',
        fontSize: 14,
        color: p.bg,
      ),
      behavior: SnackBarBehavior.floating,
      shape: shape,
    ),
  );
}
