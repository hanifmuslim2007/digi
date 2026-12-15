import 'package:flutter/material.dart';

/// Design token warna DiGi untuk Light Mode dan Dark Mode.
///
/// Komponen UI sebaiknya membaca token dari `context.palette` agar
/// mengikuti tema aplikasi secara konsisten, bukan warna hardcoded.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.textSubtle,
    required this.accent,
    required this.onAccent,
    required this.danger,
    required this.dangerSoft,
    required this.outline,
    required this.inputBackground,
    required this.iconColor,
    required this.success,
    required this.warning,
  });

  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color textSubtle;
  final Color accent;
  final Color onAccent;
  final Color danger;
  final Color dangerSoft;
  final Color outline;
  final Color inputBackground;
  final Color iconColor;
  final Color success;
  final Color warning;

  Color get card => surface;
  Color get discount => accent;

  static const dark = AppPalette(
    background: Color(0xFF0C1017),
    surface: Color(0xFF161D28),
    surfaceAlt: Color(0xFF202936),
    border: Color(0xFF334155),
    text: Color(0xFFF8FAFC),
    textMuted: Color(0xFFA8B6C8),
    textSubtle: Color(0xFF8B9BB4),
    accent: Color(0xFFBBF76A),
    onAccent: Color(0xFF13200D),
    danger: Color(0xFFF87171),
    dangerSoft: Color(0xFFFECACA),
    outline: Color(0xFF3F6212),
    inputBackground: Color(0xFF1A2433),
    iconColor: Color(0xFFCBD5E1),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
  );

  static const light = AppPalette(
    background: Color(0xFFF4F6F9),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFE8EEF5),
    border: Color(0xFFC4D0DE),
    text: Color(0xFF0F172A),
    textMuted: Color(0xFF475569),
    textSubtle: Color(0xFF64748B),
    accent: Color(0xFF3E7A08),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFB91C1C),
    dangerSoft: Color(0xFF991B1B),
    outline: Color(0xFF7FA85B),
    inputBackground: Color(0xFFFFFFFF),
    iconColor: Color(0xFF334155),
    success: Color(0xFF15803D),
    warning: Color(0xFFB45309),
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? border,
    Color? text,
    Color? textMuted,
    Color? textSubtle,
    Color? accent,
    Color? onAccent,
    Color? danger,
    Color? dangerSoft,
    Color? outline,
    Color? inputBackground,
    Color? iconColor,
    Color? success,
    Color? warning,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      border: border ?? this.border,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      textSubtle: textSubtle ?? this.textSubtle,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      outline: outline ?? this.outline,
      inputBackground: inputBackground ?? this.inputBackground,
      iconColor: iconColor ?? this.iconColor,
      success: success ?? this.success,
      warning: warning ?? this.warning,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color mix(Color? a, Color? b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceAlt: mix(surfaceAlt, other.surfaceAlt),
      border: mix(border, other.border),
      text: mix(text, other.text),
      textMuted: mix(textMuted, other.textMuted),
      textSubtle: mix(textSubtle, other.textSubtle),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      danger: mix(danger, other.danger),
      dangerSoft: mix(dangerSoft, other.dangerSoft),
      outline: mix(outline, other.outline),
      inputBackground: mix(inputBackground, other.inputBackground),
      iconColor: mix(iconColor, other.iconColor),
      success: mix(success, other.success),
      warning: mix(warning, other.warning),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.dark;
}

class AppTheme {
  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);

  static ThemeData get light => _build(AppPalette.light, Brightness.light);

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    OutlineInputBorder inputBorder(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: palette.background,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: palette.accent,
        onPrimary: palette.onAccent,
        secondary: palette.accent,
        onSecondary: palette.onAccent,
        surface: palette.surface,
        onSurface: palette.text,
        error: palette.danger,
        onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.text,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: palette.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.inputBackground,
        labelStyle: TextStyle(color: palette.textMuted),
        hintStyle: TextStyle(color: palette.textSubtle),
        border: inputBorder(palette.border),
        enabledBorder: inputBorder(palette.border),
        focusedBorder: inputBorder(palette.accent),
        errorBorder: inputBorder(palette.danger),
        focusedErrorBorder: inputBorder(palette.danger),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: palette.iconColor),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: palette.accent),
      extensions: <ThemeExtension<dynamic>>[palette],
    );
  }
}
