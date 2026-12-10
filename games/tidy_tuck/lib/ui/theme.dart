import 'package:flutter/material.dart';

import 'palette.dart';

const display = 'Fredoka';
const body = 'DMSans';

ThemeData tidyTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: TT.sage,
    surface: TT.card,
    primary: TT.sageDeep,
    secondary: TT.coral,
    onSurface: TT.ink,
  );
  TextStyle d(double size, [FontWeight w = FontWeight.w600]) =>
      TextStyle(fontFamily: display, fontSize: size, fontWeight: w, color: TT.ink, height: 1.12);
  TextStyle b(double size, [FontWeight w = FontWeight.w400]) =>
      TextStyle(fontFamily: body, fontSize: size, fontWeight: w, color: TT.ink, height: 1.35);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: TT.paper,
    fontFamily: body,
    textTheme: TextTheme(
      displaySmall: d(34),
      headlineMedium: d(28),
      headlineSmall: d(23),
      titleLarge: d(20),
      titleMedium: d(17),
      titleSmall: d(15),
      bodyLarge: b(16),
      bodyMedium: b(14.5),
      bodySmall: b(12.5),
      labelLarge: b(15, FontWeight.w700),
      labelMedium: b(13, FontWeight.w600),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: TT.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      titleTextStyle: d(22),
      contentTextStyle: b(15),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: TT.sageDeep,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 48),
        textStyle: const TextStyle(fontFamily: display, fontSize: 17, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: TT.sageDeep,
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(fontFamily: body, fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : TT.inkSoft),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? TT.sageDeep : TT.line),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: TT.ink,
      contentTextStyle: b(14.5).copyWith(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
