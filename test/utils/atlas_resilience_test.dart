import 'dart:convert';

import 'package:PiliPlus/models/common/video/video_decode_type.dart';
import 'package:PiliPlus/utils/color_utils.dart';
import 'package:PiliPlus/utils/subtitle_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Atlas resilience regressions', () {
    test('unknown video codec falls back to AVC instead of throwing', () {
      expect(
        VideoDecodeFormatType.fromString('unknown-codec'),
        VideoDecodeFormatType.AVC,
      );
      expect(
        VideoDecodeFormatType.fromString('hev1.1.6'),
        VideoDecodeFormatType.HEVC,
      );
    });

    test('malformed colors fall back to a neutral gray', () {
      expect(ColourUtils.parse2Int('#112233'), 0xFF112233);
      expect(ColourUtils.parse2Int('112233'), 0xFF112233);
      expect(ColourUtils.parse2Int('not-a-color'), 0xFF888888);
      expect(ColourUtils.parse2Int('#zzzzzz'), 0xFF888888);
      expect(() => ColourUtils.parseMedalColor('bad'), returnsNormally);
    });

    test('subtitle JSON export returns valid encoded JSON', () {
      final raw = [
        {'from': 0.5, 'to': 1.25, 'content': '你好', 'location': 2},
      ];
      final encoded = SubtitleUtils.json2Json(raw);
      expect(jsonDecode(encoded), raw);
    });
  });
}
