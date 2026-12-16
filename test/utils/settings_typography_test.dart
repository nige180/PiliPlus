import 'dart:io';

import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/pages/setting/widgets/normal_item.dart';
import 'package:PiliPlus/pages/setting/widgets/setting_style.dart';
import 'package:PiliPlus/utils/reading_palette.dart';
import 'package:PiliPlus/utils/typography.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final font = File('/usr/share/fonts/truetype/wqy/wqy-zenhei.ttc');
    if (font.existsSync()) {
      await (FontLoader('Preview')
            ..addFont(Future.value(font.readAsBytesSync().buffer.asByteData())))
          .load();
    }
  });

  for (final brightness in Brightness.values) {
    for (final width in [320.0, 393.0]) {
      testWidgets('Settings row typography $brightness $width', (tester) async {
        final scheme = readingPalette(
          ColorScheme.fromSeed(
            seedColor: AppPalette.brandLight,
            brightness: brightness,
          ),
          pureBlack: false,
          neutral: true,
          strongText: false,
        );
        final theme = ThemeData(
          useMaterial3: true,
          colorScheme: scheme,
          fontFamily: 'Preview',
          textTheme: AppTypography.textTheme(
            colorScheme: scheme,
            fontFamily: 'Preview',
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Material(
              color: scheme.surface,
              child: Center(
                child: SizedBox(
                  width: width,
                  child: MediaQuery(
                    data: MediaQueryData(
                      textScaler: TextScaler.linear(width == 320 ? 1.4 : 1),
                    ),
                    child: Material(
                      color: scheme.surfaceContainerLow,
                      borderRadius: Style.cardRadius,
                      clipBehavior: Clip.antiAlias,
                      child: NormalItem(
                        leading: const Icon(AppIcons.style),
                        title: '横屏适配',
                        subtitle: '启用横屏布局与逻辑，平板、折叠屏等可开启；建议全屏方向设为【不改变当前方向】',
                        getTrailing: (theme) =>
                            Text('100%', style: SettingStyle.value(theme)),
                        onTap: (_, _) {},
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final title = tester.widget<Text>(find.text('横屏适配'));
        expect(title.style?.fontSize, 15);
        expect(title.style?.fontWeight, FontWeight.w500);
        final subtitle = tester.widget<Text>(find.textContaining('启用横屏布局'));
        expect(subtitle.style?.fontSize, 13);
        expect(subtitle.style?.fontWeight, FontWeight.w400);
        expect(tester.getSize(find.byType(NormalItem)).height, greaterThan(56));
      });
    }
  }
}
