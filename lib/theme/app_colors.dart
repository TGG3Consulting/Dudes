// СГЕНЕРИРОВАНО из design/tokens.json. Руками не править.
// Любой цвет в приложении берётся отсюда: context.c.accent, context.c.bgBase и т.д.
import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color bgBase;
  final Color bgRaised;
  final Color bgOverlay;
  final Color bgInverse;
  final Color line;
  final Color lineStrong;
  final Color ink;
  final Color inkMuted;
  final Color inkFaint;
  final Color inkInverse;
  final Color accent;
  final Color accentPressed;
  final Color accentWash;
  final Color accentInk;
  final Color onAccent;
  final Color focus;
  final Color skeleton;
  final Color scrim;
  final Color error;
  final Color errorFill;
  final Color errorWash;
  final Color success;
  final Color successFill;
  final Color successWash;
  final Color onSignal;
  final Color statusPending;
  final Color statusPendingWash;
  final Color statusDone;
  final Color statusDoneWash;

  const AppColors({
    required this.bgBase,
    required this.bgRaised,
    required this.bgOverlay,
    required this.bgInverse,
    required this.line,
    required this.lineStrong,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.inkInverse,
    required this.accent,
    required this.accentPressed,
    required this.accentWash,
    required this.accentInk,
    required this.onAccent,
    required this.focus,
    required this.skeleton,
    required this.scrim,
    required this.error,
    required this.errorFill,
    required this.errorWash,
    required this.success,
    required this.successFill,
    required this.successWash,
    required this.onSignal,
    required this.statusPending,
    required this.statusPendingWash,
    required this.statusDone,
    required this.statusDoneWash,
  });

  static const AppColors light = AppColors(
    bgBase: const Color(0xFFFFFFFF),
    bgRaised: const Color(0xFFF5F5F5),
    bgOverlay: const Color(0xFFFFFFFF),
    bgInverse: const Color(0xFF0A0A0A),
    line: const Color(0xFFE5E5E5),
    lineStrong: const Color(0xFFC8C8C8),
    ink: const Color(0xFF0A0A0A),
    inkMuted: const Color(0xFF5E5E5E),
    inkFaint: const Color(0xFF6E6E6E),
    inkInverse: const Color(0xFFFFFFFF),
    accent: const Color(0xFFFF9100),
    accentPressed: const Color(0xFFD97A00),
    accentWash: const Color(0x1FFF9100),
    accentInk: const Color(0xFF9C5200),
    onAccent: const Color(0xFF0A0A0A),
    focus: const Color(0xFF9C5200),
    skeleton: const Color(0xFFECECEC),
    scrim: const Color(0x990A0A0A),
    error: const Color(0xFFB91C1C),
    errorFill: const Color(0xFFEF4444),
    errorWash: const Color(0x19EF4444),
    success: const Color(0xFF136B34),
    successFill: const Color(0xFF22C55E),
    successWash: const Color(0x1922C55E),
    onSignal: const Color(0xFF0A0A0A),
    statusPending: const Color(0xFF5E5E5E),
    statusPendingWash: const Color(0x195E5E5E),
    statusDone: const Color(0xFF0A0A0A),
    statusDoneWash: const Color(0x0F0A0A0A),
  );

  static const AppColors dark = AppColors(
    bgBase: const Color(0xFF0A0A0A),
    bgRaised: const Color(0xFF151515),
    bgOverlay: const Color(0xFF1F1F1F),
    bgInverse: const Color(0xFFFFFFFF),
    line: const Color(0xFF2A2A2A),
    lineStrong: const Color(0xFF3F3F3F),
    ink: const Color(0xFFFFFFFF),
    inkMuted: const Color(0xFFADADAD),
    inkFaint: const Color(0xFF868686),
    inkInverse: const Color(0xFF0A0A0A),
    accent: const Color(0xFFFF9100),
    accentPressed: const Color(0xFFD97A00),
    accentWash: const Color(0x24FF9100),
    accentInk: const Color(0xFFFFA338),
    onAccent: const Color(0xFF0A0A0A),
    focus: const Color(0xFFFFA338),
    skeleton: const Color(0xFF1C1C1C),
    scrim: const Color(0xCC0A0A0A),
    error: const Color(0xFFF87171),
    errorFill: const Color(0xFFEF4444),
    errorWash: const Color(0x24EF4444),
    success: const Color(0xFF4ADE80),
    successFill: const Color(0xFF22C55E),
    successWash: const Color(0x2422C55E),
    onSignal: const Color(0xFF0A0A0A),
    statusPending: const Color(0xFFADADAD),
    statusPendingWash: const Color(0x1FADADAD),
    statusDone: const Color(0xFFFFFFFF),
    statusDoneWash: const Color(0x1AFFFFFF),
  );

  @override
  AppColors copyWith({
    Color? bgBase,
    Color? bgRaised,
    Color? bgOverlay,
    Color? bgInverse,
    Color? line,
    Color? lineStrong,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? inkInverse,
    Color? accent,
    Color? accentPressed,
    Color? accentWash,
    Color? accentInk,
    Color? onAccent,
    Color? focus,
    Color? skeleton,
    Color? scrim,
    Color? error,
    Color? errorFill,
    Color? errorWash,
    Color? success,
    Color? successFill,
    Color? successWash,
    Color? onSignal,
    Color? statusPending,
    Color? statusPendingWash,
    Color? statusDone,
    Color? statusDoneWash,
  }) {
    return AppColors(
      bgBase: bgBase ?? this.bgBase,
      bgRaised: bgRaised ?? this.bgRaised,
      bgOverlay: bgOverlay ?? this.bgOverlay,
      bgInverse: bgInverse ?? this.bgInverse,
      line: line ?? this.line,
      lineStrong: lineStrong ?? this.lineStrong,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkFaint: inkFaint ?? this.inkFaint,
      inkInverse: inkInverse ?? this.inkInverse,
      accent: accent ?? this.accent,
      accentPressed: accentPressed ?? this.accentPressed,
      accentWash: accentWash ?? this.accentWash,
      accentInk: accentInk ?? this.accentInk,
      onAccent: onAccent ?? this.onAccent,
      focus: focus ?? this.focus,
      skeleton: skeleton ?? this.skeleton,
      scrim: scrim ?? this.scrim,
      error: error ?? this.error,
      errorFill: errorFill ?? this.errorFill,
      errorWash: errorWash ?? this.errorWash,
      success: success ?? this.success,
      successFill: successFill ?? this.successFill,
      successWash: successWash ?? this.successWash,
      onSignal: onSignal ?? this.onSignal,
      statusPending: statusPending ?? this.statusPending,
      statusPendingWash: statusPendingWash ?? this.statusPendingWash,
      statusDone: statusDone ?? this.statusDone,
      statusDoneWash: statusDoneWash ?? this.statusDoneWash,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      bgBase: Color.lerp(bgBase, other.bgBase, t)!,
      bgRaised: Color.lerp(bgRaised, other.bgRaised, t)!,
      bgOverlay: Color.lerp(bgOverlay, other.bgOverlay, t)!,
      bgInverse: Color.lerp(bgInverse, other.bgInverse, t)!,
      line: Color.lerp(line, other.line, t)!,
      lineStrong: Color.lerp(lineStrong, other.lineStrong, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkFaint: Color.lerp(inkFaint, other.inkFaint, t)!,
      inkInverse: Color.lerp(inkInverse, other.inkInverse, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentPressed: Color.lerp(accentPressed, other.accentPressed, t)!,
      accentWash: Color.lerp(accentWash, other.accentWash, t)!,
      accentInk: Color.lerp(accentInk, other.accentInk, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      focus: Color.lerp(focus, other.focus, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorFill: Color.lerp(errorFill, other.errorFill, t)!,
      errorWash: Color.lerp(errorWash, other.errorWash, t)!,
      success: Color.lerp(success, other.success, t)!,
      successFill: Color.lerp(successFill, other.successFill, t)!,
      successWash: Color.lerp(successWash, other.successWash, t)!,
      onSignal: Color.lerp(onSignal, other.onSignal, t)!,
      statusPending: Color.lerp(statusPending, other.statusPending, t)!,
      statusPendingWash: Color.lerp(statusPendingWash, other.statusPendingWash, t)!,
      statusDone: Color.lerp(statusDone, other.statusDone, t)!,
      statusDoneWash: Color.lerp(statusDoneWash, other.statusDoneWash, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get c => Theme.of(this).extension<AppColors>()!;
}
