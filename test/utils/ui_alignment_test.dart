import 'dart:io';
import 'dart:ui' as ui;

import 'package:PiliPlus/jade/home_grid.dart';
import 'package:PiliPlus/jade/surfaces.dart';
import 'package:PiliPlus/common/widgets/svg/level_icon.dart';
import 'package:PiliPlus/common/widgets/toolbar_icon.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/action_item.dart';
import 'package:PiliPlus/utils/reading_palette.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const actions = [
    ToolbarIconType.like,
    ToolbarIconType.coin,
    ToolbarIconType.fav,
    ToolbarIconType.share,
  ];
  const labels = ['1.2万', '267', '1,024', '分享'];
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final item in {
      'Preview': '/usr/share/fonts/truetype/wqy/wqy-zenhei.ttc',
      'MaterialIcons':
          '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    }.entries) {
      final file = File(item.value);
      if (file.existsSync()) {
        final loader = FontLoader(item.key)
          ..addFont(Future.value(file.readAsBytesSync().buffer.asByteData()));
        await loader.load();
      }
    }
  });
  for (final brightness in Brightness.values) {
    for (final width in [320.0, 360.0, 393.0, 430.0, 800.0]) {
      testWidgets('Home feed $brightness $width', (tester) async {
        final key = GlobalKey();
        final compact = width == 360;
        final lines = compact ? 1 : 2;
        final columns = width == 800 ? 4 : 2;
        var refreshed = false;
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(brightness: brightness, fontFamily: 'Preview'),
            home: Center(
              child: RepaintBoundary(
                key: key,
                child: SizedBox(
                  width: width,
                  height: 580,
                  child: MediaQuery(
                    data: MediaQueryData(
                      textScaler: TextScaler.linear(width == 320 ? 1.6 : 1),
                    ),
                    child: Material(
                      child: CustomScrollView(
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            sliver: HomeGrid(
                              mode: width == 800 ? 0 : 2,
                              maxWidth: 240,
                              viewportWidth: width - 8,
                              itemCount: 12,
                              marker: 3,
                              titleLines: lines,
                              compact: compact,
                              refresh: () => refreshed = true,
                              itemBuilder: (_, i) => JadeStory(
                                key: ValueKey(i),
                                compact: compact,
                                titleLines: lines,
                                cover: ColoredBox(
                                  color: i.isEven
                                      ? const Color(0xff4a8685)
                                      : const Color(0xff48628a),
                                ),
                                title: '第 $i 集 · 一次穿越山海的旅行，带上相机去看日落和星空',
                                author: 'UP · 旅行记录与自然摄影频道',
                                stats: const Text(
                                  '▷ 23.8万  1.2万',
                                  style: TextStyle(color: Colors.white),
                                ),
                                duration: '1:02:56',
                                menu: const SizedBox.square(
                                  dimension: 40,
                                  child: Icon(Icons.more_vert),
                                ),
                                open: () {},
                                hold: () {},
                              ),
                            ),
                          ),
                        ],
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
        Rect card(int i) => tester.getRect(find.byKey(ValueKey(i)));
        expect(card(0).top, card(1).top);
        expect(card(1).left - card(0).right, closeTo(4, .01));
        if (columns == 2) {
          expect(card(2).top - card(0).bottom, closeTo(4, .01));
        } else {
          expect(card(2).left - card(1).right, closeTo(4, .01));
        }
        expect(
          card(0).width,
          closeTo((width - 8 - (columns - 1) * 4) / columns, .01),
        );
        final marker = find.byKey(const ValueKey('home-refresh-marker'));
        expect(
          tester.getCenter(marker).dx,
          closeTo(tester.getCenter(find.byKey(key)).dx, 1),
        );
        expect(card(3).left, card(0).left);
        expect(card(3).top, greaterThan(card(2).bottom));
        if (Platform.environment['GITHUB_ACTIONS'] == 'true') {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final image = await boundary.toImage(pixelRatio: 2);
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            Directory('build/ui-preview').createSync(recursive: true);
            File(
              'build/ui-preview/home-${brightness.name}-${width.toInt()}.png',
            ).writeAsBytesSync(png!.buffer.asUint8List());
            image.dispose();
          });
        }
        await tester.tap(marker);
        await tester.pumpAndSettle();
        expect(refreshed, isTrue);
      });
    }
    for (final width in [320.0, 412.0]) {
      testWidgets('Aligned controls $brightness $width', (tester) async {
        final key = GlobalKey();
        final palette = readingPalette(
          ColorScheme.fromSeed(
            seedColor: const Color(0xFFFF6699),
            brightness: brightness,
          ),
          pureBlack: false,
          neutral: true,
          strongText: false,
        );
        var tapped = false;
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(colorScheme: palette, fontFamily: 'Preview'),
            home: Center(
              child: MediaQuery(
                data: MediaQueryData(
                  textScaler: TextScaler.linear(width == 320 ? 1.3 : 1),
                ),
                child: RepaintBoundary(
                  key: key,
                  child: SizedBox(
                    width: width,
                    child: Material(
                      color: palette.surface,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 48,
                            child: JadeHeader(
                              avatar: const Icon(Icons.person_rounded),
                              hint: '搜索视频、番剧、UP 主和更多精彩内容',
                              onSearch: () {
                                tapped = true;
                              },
                              messages: const SizedBox.square(
                                dimension: 48,
                                child: Icon(Icons.notifications_none),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              for (int i = 0; i <= 6; i++)
                                UserLevel(i, height: 14),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 60,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (int i = 0; i < 4; i++)
                                  ActionItem(
                                    icon: const Icon(Icons.favorite),
                                    toolbarIcon: actions[i],
                                    text: labels[i],
                                    selectStatus: i == 0,
                                    semanticsLabel: labels[i],
                                    onTap: () {},
                                  ),
                              ],
                            ),
                          ),
                        ],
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
        final icons = find.byType(ToolbarIcon);
        expect(icons, findsNWidgets(4));
        for (int i = 0; i < 4; i++) {
          final center = tester.getCenter(icons.at(i));
          expect(center.dy, closeTo(tester.getCenter(icons.first).dy, .5));
          expect(
            center.dx,
            closeTo(tester.getCenter(find.text(labels[i])).dx, .5),
          );
          expect(tester.getSize(icons.at(i)), const Size.square(24));
        }
        expect(
          tester.getCenter(find.byIcon(Icons.search_rounded)).dy,
          closeTo(
            tester.getCenter(find.byIcon(Icons.notifications_none)).dy,
            .5,
          ),
        );
        if (Platform.environment['GITHUB_ACTIONS'] == 'true') {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final image = await boundary.toImage(pixelRatio: 2);
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            Directory('build/ui-preview').createSync(recursive: true);
            File(
              'build/ui-preview/${brightness.name}-${width.toInt()}.png',
            ).writeAsBytesSync(png!.buffer.asUint8List());
            image.dispose();
          });
        }
        await tester.tap(find.byIcon(Icons.search_rounded));
        expect(tapped, isTrue);
        await tester.pumpAndSettle();
      });
    }
  }
}
