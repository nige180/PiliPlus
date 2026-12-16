import 'package:PiliPlus/common/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

// Apply tone changes before building widgets so text and controls share a palette.
ColorScheme readingPalette(
  ColorScheme base, {
  required bool pureBlack,
  required bool neutral,
  required bool strongText,
}) {
  final dark = base.brightness == Brightness.dark;
  final black = dark && pureBlack;
  final page = black
      ? AppPalette.pageBlack
      : dark
      ? AppPalette.pageDark
      : AppPalette.pageLight;
  final card = black
      ? AppPalette.cardBlack
      : dark
      ? AppPalette.cardDark
      : AppPalette.cardLight;
  final nested = black
      ? AppPalette.nestedBlack
      : dark
      ? AppPalette.nestedDark
      : AppPalette.nestedLight;
  final field = black
      ? AppPalette.fieldBlack
      : dark
      ? AppPalette.fieldDark
      : AppPalette.fieldLight;
  final scheme = neutral || black
      ? base.copyWith(
          surface: page,
          surfaceContainerLowest: black ? const Color(0xFF0B0D11) : card,
          surfaceContainerLow: card,
          surfaceContainer: black ? const Color(0xFF0F1116) : card,
          surfaceContainerHigh: field,
          surfaceContainerHighest: nested,
          inverseSurface: dark
              ? const Color(0xFFECF0F5)
              : const Color(0xFF2B3038),
          onInverseSurface: dark
              ? const Color(0xFF161A21)
              : const Color(0xFFF5F6F8),
          onSurface: dark ? AppPalette.text1Dark : AppPalette.text1Light,
          onSurfaceVariant: dark ? AppPalette.text3Dark : AppPalette.text3Light,
          outline: dark ? AppPalette.text2Dark : AppPalette.text2Light,
          outlineVariant: dark ? AppPalette.lineDark : AppPalette.lineLight,
        )
      : base;
  if (!strongText) return scheme;
  final ink = dark ? AppPalette.text1Dark : AppPalette.text1Light;
  return scheme.copyWith(onSurfaceVariant: ink, outline: ink);
}
