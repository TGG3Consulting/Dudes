// Тема приложения Dude's. Подключается один раз в MaterialApp и больше нигде не переопределяется.
// Шрифты идут через google_fonts (см. app_text.dart), локальные ttf не нужны.
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_metrics.dart';
import 'app_text.dart';

ThemeData _build(AppColors c, Brightness b) {
  final btnShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
  );
  // btn base: padding 0 20px → horizontal 20px (AppSpace.space5)
  const btnPadding = EdgeInsets.symmetric(horizontal: AppSpace.space5);

  return ThemeData(
    useMaterial3: true,
    brightness: b,
    scaffoldBackgroundColor: c.bgBase,
    canvasColor: c.bgBase,
    dividerColor: c.line,
    textTheme: TextTheme(
      displayLarge: AppText.headingXl,
      headlineMedium: AppText.headingLg,
      titleLarge: AppText.headingMd,
      titleMedium: AppText.bodyLg,
      bodyLarge: AppText.bodyMd,
      bodyMedium: AppText.bodySm,
      labelLarge: AppText.label,
      labelSmall: AppText.caption,
    ).apply(bodyColor: c.ink, displayColor: c.ink),
    colorScheme: ColorScheme(
      brightness: b,
      primary: c.accent,
      onPrimary: c.onAccent,
      secondary: c.accent,
      onSecondary: c.onAccent,
      error: c.errorFill,
      onError: c.onSignal,
      surface: c.bgRaised,
      onSurface: c.ink,
    ),
    // ── Кнопки по макету ────────────────────────────────────────────────────
    // ElevatedButton = btn--primary
    //   default:  background accent, color on-accent
    //   pressed:  background accent-pressed  (btn--pressed из CSS)
    //   disabled: background bg-raised, color ink-faint, no border
    //   height 56px, border-radius 14px, padding 0 20px
    //   font: Manrope 15/700, letter-spacing .04em
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return c.bgRaised;
          if (states.contains(WidgetState.pressed)) return c.accentPressed;
          return c.accent;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return c.inkFaint;
          return c.onAccent;
        }),
        // Нажатие полностью меняет фон — overlay не нужен
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        shadowColor: const WidgetStatePropertyAll(Colors.transparent),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(0),
        minimumSize: const WidgetStatePropertyAll(Size.fromHeight(AppSpace.space14)),
        shape: WidgetStatePropertyAll(btnShape),
        textStyle: WidgetStatePropertyAll(AppText.label),
        padding: const WidgetStatePropertyAll(btnPadding),
      ),
    ),
    // OutlinedButton = btn--ghost
    //   default:  border line-strong, color ink
    //   pressed:  overlay accent-wash
    //   disabled: background bg-raised, color ink-faint, border transparent
    //   height 56px, border-radius 14px, padding 0 20px
    //   font: Manrope 15/700, letter-spacing .04em
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return c.inkFaint;
          return c.ink;
        }),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return c.bgRaised;
          return Colors.transparent;
        }),
        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return const BorderSide(color: Colors.transparent);
          }
          return BorderSide(color: c.lineStrong);
        }),
        overlayColor: WidgetStatePropertyAll(c.accentWash),
        elevation: const WidgetStatePropertyAll(0),
        minimumSize: const WidgetStatePropertyAll(Size.fromHeight(AppSpace.space14)),
        shape: WidgetStatePropertyAll(btnShape),
        textStyle: WidgetStatePropertyAll(AppText.label),
        padding: const WidgetStatePropertyAll(btnPadding),
      ),
    ),
    // TextButton = btn--quiet
    //   color ink-muted, no uppercase, no letter-spacing, font-weight 600
    //   disabled: color ink-faint
    //   height 56px, border-radius 14px, padding 0 20px
    //   font: Manrope 15/600
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return c.inkFaint;
          return c.inkMuted;
        }),
        overlayColor: WidgetStatePropertyAll(c.accentWash),
        minimumSize: const WidgetStatePropertyAll(Size.fromHeight(AppSpace.space14)),
        shape: WidgetStatePropertyAll(btnShape),
        // btn--quiet: text-transform none, letter-spacing 0, font-weight 600
        textStyle: WidgetStatePropertyAll(
          AppText.bodyMd.copyWith(fontWeight: FontWeight.w600),
        ),
        padding: const WidgetStatePropertyAll(btnPadding),
      ),
    ),
    extensions: <ThemeExtension<dynamic>>[c],
  );
}

class AppTheme {
  static ThemeData get light => _build(AppColors.light, Brightness.light);
  static ThemeData get dark => _build(AppColors.dark, Brightness.dark);
}
