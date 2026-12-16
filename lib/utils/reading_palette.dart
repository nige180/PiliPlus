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
  Color tone(Color light, Color night) => dark ? night : light;
  final card = dark ? AppPalette.cardDark : AppPalette.cardLight;
  final scheme = neutral || black
      ? base.copyWith(
          surface: black ? Colors.black : card,
          surfaceContainerLowest: black ? Colors.black : card,
          surfaceContainerLow: black ? const Color(0xFF0B0C11) : card,
          surfaceContainer: black
              ? const Color(0xFF101217)
              : tone(AppPalette.containerLight, AppPalette.containerDark),
          surfaceContainerHigh: black
              ? const Color(0xFF181C24)
              : dark
              ? AppPalette.fieldDark
              : AppPalette.fieldLight,
          surfaceContainerHighest: black
              ? const Color(0xFF202531)
              : dark
              ? AppPalette.highestDark
              : AppPalette.highestLight,
          onInverseSurface: tone(
            const Color(0xFFF4F6FB),
            const Color(0xFF22252D),
          ),
          inverseSurface: tone(
            const Color(0xFF2C303A),
            const Color(0xFFE9ECF4),
          ),
          onSurface: dark ? AppPalette.text1Dark : AppPalette.text1Light,
          onSurfaceVariant: dark ? AppPalette.text3Dark : AppPalette.text3Light,
          outline: dark ? AppPalette.text2Dark : AppPalette.text2Light,
          outlineVariant: dark ? AppPalette.lineDark : AppPalette.lineLight,
        )
      : base;
  if (!strongText) return scheme;
  final ink = tone(const Color(0xFF2F3542), const Color(0xFFE8ECF5));
  return scheme.copyWith(onSurfaceVariant: ink, outline: ink);
}
