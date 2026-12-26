import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

const _fontFamily = 'IBM Plex Sans Arabic';

abstract final class AppTheme {
  static final light = _build(AppColors.light, Brightness.light);
  static final dark = _build(AppColors.dark, Brightness.dark);
}

ThemeData _build(AppColors colors, Brightness brightness) {
  final scheme = ColorScheme(
    brightness: brightness,
    primary: colors.primary,
    onPrimary: colors.surface,
    secondary: colors.accent,
    onSecondary: colors.onAccent,
    error: colors.expiredText,
    onError: colors.surface,
    surface: colors.surface,
    onSurface: colors.text,
    onSurfaceVariant: colors.textSecondary,
    outline: colors.border,
  );
  final base = ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.background,
    fontFamily: _fontFamily,
    extensions: [colors],
  );

  TextStyle style(double size, FontWeight weight, double height, Color color) =>
      TextStyle(
        fontFamily: _fontFamily,
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: color,
      );
  // Strong enough to find a field, quieter than its text.
  final outline = Color.lerp(colors.border, colors.textSecondary, 0.6)!;
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color, width: width),
  );

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      displaySmall: style(34, FontWeight.w600, 1.3, colors.text),
      headlineSmall: style(24, FontWeight.w600, 1.4, colors.text),
      titleMedium: style(18, FontWeight.w600, 1.45, colors.text),
      bodyLarge: style(16, FontWeight.w400, 1.6, colors.text),
      bodyMedium: style(15, FontWeight.w400, 1.6, colors.textSecondary),
      labelLarge: style(16, FontWeight.w600, 1.4, colors.text),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.background,
      foregroundColor: colors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      titleTextStyle: style(22, FontWeight.w600, 1.4, colors.text),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size.fromHeight(52)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        textStyle: WidgetStatePropertyAll(
          style(17, FontWeight.w600, 1.4, colors.onAccent),
        ),
        foregroundColor: WidgetStatePropertyAll(colors.onAccent),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.pressed)
              ? colors.accentPressed
              : colors.accent,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.primary,
        minimumSize: const Size.fromHeight(52),
        side: BorderSide(color: outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: style(17, FontWeight.w600, 1.4, colors.primary),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.primary,
        minimumSize: const Size(48, 48),
        textStyle: style(15, FontWeight.w600, 1.4, colors.primary),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: style(16, FontWeight.w500, 1.4, colors.textSecondary),
      hintStyle: style(15, FontWeight.w400, 1.5, colors.textSecondary),
      errorMaxLines: 3,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      enabledBorder: border(outline, 1),
      disabledBorder: border(colors.border, 1),
      focusedBorder: border(colors.primary, 2),
      errorBorder: border(colors.expiredText, 1),
      focusedErrorBorder: border(colors.expiredText, 2),
    ),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      backgroundColor: Colors.transparent,
      selectedColor: colors.primary,
      side: BorderSide(color: outline),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelStyle: style(15, FontWeight.w500, 1.4, colors.text).copyWith(
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.surface
              : colors.text,
        ),
      ),
      iconTheme: IconThemeData(size: 18, color: colors.textSecondary),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      titleTextStyle: style(20, FontWeight.w600, 1.4, colors.text),
      contentTextStyle: style(15, FontWeight.w400, 1.6, colors.textSecondary),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? colors.primary
              : colors.textSecondary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? style(13, FontWeight.w600, 1.4, colors.text)
            : style(13, FontWeight.w500, 1.4, colors.textSecondary),
      ),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(),
      endShape: const RoundedRectangleBorder(),
    ),
    listTileTheme: ListTileThemeData(
      selectedTileColor: colors.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colors.surface
            : colors.textSecondary,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colors.primary
            : colors.background,
      ),
      trackOutlineColor: WidgetStatePropertyAll(colors.textSecondary),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colors.text,
      contentTextStyle: style(15, FontWeight.w500, 1.5, colors.background),
      actionTextColor: colors.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      behavior: SnackBarBehavior.floating,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.primary,
      linearTrackColor: colors.border,
    ),
  );
}
