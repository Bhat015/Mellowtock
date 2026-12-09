import 'package:flutter/material.dart';

abstract final class MayhemColors {
  static const cream = Color(0xFFFFF8EC);
  static const paper = Color(0xFFFFFCF6);
  static const ink = Color(0xFF263F39);
  static const muted = Color(0xFF647267);
  static const coral = Color(0xFFE97C61);
  static const coralDark = Color(0xFFB64E3A);
  static const mint = Color(0xFFB7DACA);
  static const teal = Color(0xFF477B6D);
  static const gold = Color(0xFFE6B65B);
  static const line = Color(0xFFE8DECC);
}

ThemeData mayhemTheme() => ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: MayhemColors.cream,
  fontFamily: 'DM Sans',
  colorScheme: ColorScheme.fromSeed(
    seedColor: MayhemColors.teal,
    primary: MayhemColors.ink,
    surface: MayhemColors.paper,
  ),
  textTheme: const TextTheme(
    displayLarge: TextStyle(
      fontFamily: 'Fredoka',
      fontSize: 56,
      height: .98,
      fontWeight: FontWeight.w600,
      color: MayhemColors.ink,
    ),
    displayMedium: TextStyle(
      fontFamily: 'Fredoka',
      fontSize: 38,
      height: 1.08,
      fontWeight: FontWeight.w500,
      color: MayhemColors.ink,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'Fredoka',
      fontSize: 28,
      fontWeight: FontWeight.w500,
      color: MayhemColors.ink,
    ),
    titleLarge: TextStyle(
      fontFamily: 'Fredoka',
      fontSize: 23,
      fontWeight: FontWeight.w500,
      color: MayhemColors.ink,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: MayhemColors.ink,
    ),
    bodyLarge: TextStyle(fontSize: 16, height: 1.45, color: MayhemColors.ink),
    bodyMedium: TextStyle(fontSize: 14, height: 1.4, color: MayhemColors.ink),
    bodySmall: TextStyle(fontSize: 12, height: 1.4, color: MayhemColors.muted),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: MayhemColors.ink,
      foregroundColor: MayhemColors.cream,
      minimumSize: const Size(48, 54),
      textStyle: const TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(48, 48),
      foregroundColor: MayhemColors.ink,
      side: const BorderSide(color: MayhemColors.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    ),
  ),
  iconButtonTheme: IconButtonThemeData(
    style: IconButton.styleFrom(
      foregroundColor: MayhemColors.ink,
      minimumSize: const Size(48, 48),
    ),
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: MayhemColors.paper,
    showDragHandle: true,
    surfaceTintColor: Colors.transparent,
  ),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: MayhemColors.ink,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
);

class SoftPanel extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsets padding;
  const SoftPanel({
    super.key,
    required this.child,
    this.color = MayhemColors.paper,
    this.padding = const EdgeInsets.all(20),
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: MayhemColors.line.withValues(alpha: .75)),
    ),
    child: child,
  );
}
