import 'package:material_ui/material_ui.dart';

/// The design tokens. Widgets read colors only from here, through `context.colors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.border,
    required this.header,
    required this.onHeader,
    required this.primary,
    required this.accent,
    required this.accentPressed,
    required this.onAccent,
    required this.text,
    required this.textSecondary,
    required this.validText,
    required this.validBackground,
    required this.soonText,
    required this.soonBackground,
    required this.expiredText,
    required this.expiredBackground,
  });

  /// Also the paper of a receipt in both themes: ink on bright paper.
  static const light = AppColors(
    background: Color(0xFFEEF0ED),
    surface: Color(0xFFFBFCFA),
    border: Color(0xFFD9DCD8),
    header: Color(0xFF4A1F4F),
    onHeader: Color(0xFFFFFFFF),
    primary: Color(0xFF4A1F4F),
    accent: Color(0xFFFF8A5B),
    accentPressed: Color(0xFFF27645),
    onAccent: Color(0xFF2A120A),
    text: Color(0xFF1B1D1E),
    textSecondary: Color(0xFF565B5D),
    validText: Color(0xFF1B6E45),
    validBackground: Color(0xFFDFF1E6),
    soonText: Color(0xFFA84B00),
    soonBackground: Color(0xFFFBEBCB),
    expiredText: Color(0xFFB3261E),
    expiredBackground: Color(0xFFFAE3E0),
  );

  /// Neutral on purpose, so the bright receipt is what stands out.
  static const dark = AppColors(
    background: Color(0xFF151617),
    surface: Color(0xFF202224),
    border: Color(0xFF34383B),
    header: Color(0xFF151617),
    onHeader: Color(0xFFF3F4F2),
    primary: Color(0xFFF3F4F2),
    accent: Color(0xFFFF8A5B),
    accentPressed: Color(0xFFF27645),
    onAccent: Color(0xFF2A120A),
    text: Color(0xFFF3F4F2),
    textSecondary: Color(0xFFA9AEB0),
    validText: Color(0xFF7FD6A4),
    validBackground: Color(0xFF1C3227),
    soonText: Color(0xFFFFB454),
    soonBackground: Color(0xFF382C16),
    expiredText: Color(0xFFFF9F97),
    expiredBackground: Color(0xFF402325),
  );

  final Color background;
  final Color surface;
  final Color border;

  /// Behind the logo: launch, welcome, sign-in and lock.
  final Color header;
  final Color onHeader;

  /// Ink for icons, selections and secondary actions.
  final Color primary;

  /// Only for the main action on a screen, never for a status.
  final Color accent;
  final Color accentPressed;
  final Color onAccent;
  final Color text;
  final Color textSecondary;
  final Color validText;
  final Color validBackground;
  final Color soonText;
  final Color soonBackground;
  final Color expiredText;
  final Color expiredBackground;

  /// The two palettes are fixed, so single colors are never overridden.
  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      border: mix(border, other.border),
      header: mix(header, other.header),
      onHeader: mix(onHeader, other.onHeader),
      primary: mix(primary, other.primary),
      accent: mix(accent, other.accent),
      accentPressed: mix(accentPressed, other.accentPressed),
      onAccent: mix(onAccent, other.onAccent),
      text: mix(text, other.text),
      textSecondary: mix(textSecondary, other.textSecondary),
      validText: mix(validText, other.validText),
      validBackground: mix(validBackground, other.validBackground),
      soonText: mix(soonText, other.soonText),
      soonBackground: mix(soonBackground, other.soonBackground),
      expiredText: mix(expiredText, other.expiredText),
      expiredBackground: mix(expiredBackground, other.expiredBackground),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
