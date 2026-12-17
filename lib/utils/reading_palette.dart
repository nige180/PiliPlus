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
  final nested = dark ? AppPalette.nestedDark : AppPalette.nestedLight;
  final scheme = neutral || black
      ? base.copyWith(
          surface: black ? Colors.black : card,
          surfaceContainerLowest: black ? Colors.black : card,
          // 卡片/导航/面板保持与页面同色系：浅色纯白，夜间中性墨色。
          surfaceContainerLow: black ? const Color(0xFF101012) : card,
          surfaceContainer: black ? const Color(0xFF161618) : card,
          surfaceContainerHigh: black
              ? const Color(0xFF1E1F22)
              : dark
              ? AppPalette.fieldDark
              : AppPalette.fieldLight,
          // 仅输入框/骨架/嵌套回复等小面积控件使用中性浅底。
          surfaceContainerHighest: black
              ? const Color(0xFF25262A)
              : nested,
          onInverseSurface: nested,
          inverseSurface: tone(
            const Color(0xFF2B2E33),
            const Color(0xFFE7E9EB),
          ),
          onSurface: dark ? AppPalette.text1Dark : AppPalette.text1Light,
          onSurfaceVariant: dark ? AppPalette.text3Dark : AppPalette.text3Light,
          outline: dark ? AppPalette.text2Dark : AppPalette.text2Light,
          outlineVariant: dark ? AppPalette.lineDark : AppPalette.lineLight,
        )
      : base;
  if (!strongText) return scheme;
  final ink = tone(const Color(0xFF2F3339), const Color(0xFFE6E8EB));
  return scheme.copyWith(onSurfaceVariant: ink, outline: ink);
}
