import 'package:PiliPlus/atlas/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final width in [320.0, 412.0]) {
    testWidgets('Search controls and history at $width', (tester) async {
      final controller = TextEditingController();
      final focus = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focus.dispose);
      var submitted = '';
      var changed = '';
      var selected = 0;
      var held = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                child: MediaQuery(
                  data: MediaQueryData(
                    textScaler: TextScaler.linear(width == 320 ? 1.5 : 1),
                  ),
                  child: Column(
                    children: [
                      AtlasQuery(
                        controller: controller,
                        focus: focus,
                        hint: '搜索视频、用户或番剧',
                        change: (s) => changed = s,
                        submit: () => submitted = controller.text,
                        clear: controller.clear,
                      ),
                      AtlasResultRow(
                        history: true,
                        title: const Text('测试历史词条'),
                        onTap: () => selected++,
                        onLongPress: () => held++,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('清空'), findsNothing);
      await tester.enterText(find.byType(TextField), 'Atlas');
      await tester.pumpAndSettle();
      expect(changed, 'Atlas');
      await tester.tap(find.byTooltip('搜索'));
      expect(submitted, 'Atlas');
      await tester.tap(find.byTooltip('清空'));
      await tester.pumpAndSettle();
      expect(controller.text, isEmpty);
      expect(focus.hasFocus, isTrue);
      expect(find.byTooltip('清空'), findsNothing);
      await tester.longPress(find.text('测试历史词条'));
      expect(held, 1);
      expect(selected, 0);
      await tester.tap(find.text('测试历史词条'));
      await tester.pumpAndSettle();
      expect(selected, 1);
      expect(tester.takeException(), isNull);
    });
  }
}
