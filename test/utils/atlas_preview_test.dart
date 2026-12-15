import 'dart:math';

import 'package:PiliPlus/atlas/player/preview_index.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Preview lookup preserves boundaries and duplicate timestamps', () {
    for (final times in <List<int>>[
      [],
      [0],
      [0, 0, 5, 5, 7, 100],
      List.generate(5000, (i) => i * 2),
    ]) {
      for (final seconds in [-1, 0, 1, 4, 5, 6, 7, 99, 100, 9998, 10001]) {
        expect(
          previewTileAt(times, seconds),
          max(0, times.where((t) => t <= seconds).length - 2),
        );
      }
    }
  });
}
