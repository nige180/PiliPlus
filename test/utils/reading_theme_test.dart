import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/utils/reading_palette.dart';
import 'package:PiliPlus/utils/typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Card scales title and author independently, not the padding', () {
    expect(AppMetric.cardTextExtent((size) => size), 82);
    expect(AppMetric.cardTextExtent((size) => size * 2), 137);
    expect(AppMetric.cardTextExtent((size) => size < 14 ? 24 : 21), 117);
  });
  for (final brightness in Brightness.values) {
    final seed = ColorScheme.fromSeed(
      seedColor: Colors.teal,
      brightness: brightness,
    );
    test('Preserve selected colors in $brightness', () {
      expect(
        readingPalette(
          seed,
          pureBlack: false,
          neutral: false,
          strongText: false,
        ),
        same(seed),
      );
      for (final black in [false, true]) {
        final scheme = readingPalette(
          seed,
          pureBlack: black,
          neutral: true,
          strongText: true,
        );
        expect(scheme.primary, seed.primary);
        expect(scheme.onPrimary, seed.onPrimary);
        expect(
          scheme.surface == Colors.black,
          black && brightness == Brightness.dark,
        );
        for (final surface in [
          scheme.surface,
          scheme.surfaceContainerHighest,
        ]) {
          final a = scheme.onSurfaceVariant.computeLuminance() + 0.05;
          final b = surface.computeLuminance() + 0.05;
          expect(a > b ? a / b : b / a, greaterThanOrEqualTo(4.5));
        }
      }
    });
    test('Reading mode preserves title and label metrics in $brightness', () {
      final normal = AppTypography.textTheme(colorScheme: seed);
      final relaxed = AppTypography.textTheme(
        colorScheme: seed,
        relaxedReading: true,
      );
      expect(
        relaxed.bodyMedium!.height!,
        greaterThan(normal.bodyMedium!.height!),
      );
      expect(relaxed.titleMedium, normal.titleMedium);
      expect(relaxed.labelSmall, normal.labelSmall);
    });
    test('Neutral palette separates page, card and field in $brightness', () {
      final seed = ColorScheme.fromSeed(
        seedColor: Colors.teal,
        brightness: brightness,
      );
      final scheme = readingPalette(
        seed,
        pureBlack: false,
        neutral: true,
        strongText: false,
      );
      expect(scheme.surface, isNot(scheme.surfaceContainerLow));
      expect(scheme.surfaceContainerLow, isNot(scheme.surfaceContainerHigh));
      expect(
        scheme.surfaceContainerLow,
        brightness == Brightness.light
            ? AppPalette.cardLight
            : AppPalette.cardDark,
      );
      expect(
        scheme.surfaceContainerHigh,
        brightness == Brightness.light
            ? AppPalette.fieldLight
            : AppPalette.fieldDark,
      );
    });
  }
}
