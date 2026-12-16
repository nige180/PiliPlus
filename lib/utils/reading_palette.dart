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
  Color tone(int light, int night) => Color(dark ? night : light);
  final card = dark ? AppPalette.cardDark : AppPalette.cardLight;
  final nested = dark ? AppPalette.nestedDark : AppPalette.nestedLight;
  final scheme = neutral || black
      ? base.copyWith(
          surface: black ? Colors.black : card,
          surfaceContainerLowest: black ? Colors.black : card,
          surfaceContainerLow: black ? const Color(0xFF121316) : card,
          surfaceContainer: black ? const Color(0xFF151619) : card,
          surfaceContainerHigh: dark
              ? AppPalette.fieldDark
              : AppPalette.fieldLight,
          surfaceContainerHighest: nested,
          onInverseSurface: nested,
          inverseSurface: tone(0xFF2B2E33, 0xFFE7E9EB),
          onSurface: dark ? AppPalette.text1Dark : AppPalette.text1Light,
          onSurfaceVariant: dark ? AppPalette.text3Dark : AppPalette.text3Light,
          outline: dark ? AppPalette.text2Dark : AppPalette.text2Light,
          outlineVariant: dark ? AppPalette.lineDark : AppPalette.lineLight,
        )
      : base;
  if (!strongText) return scheme;
  final ink = tone(0xFF303640, 0xFFE1E5ED);
  return scheme.copyWith(onSurfaceVariant: ink, outline: ink);
}
