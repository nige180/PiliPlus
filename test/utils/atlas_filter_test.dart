import 'package:PiliPlus/atlas/library_filter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Filter tabs render labels and switch on tap', (tester) async {
    var selected = -1;
    final controller = TabController(length: 5, vsync: TestVSync());
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 360,
          height: 60,
          child: AtlasLibraryFilter(
            controller: controller,
            labels: const ['全部', '视频', '番剧', '音频', '动态'],
            onTap: (index) => selected = index,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('全部'), findsOneWidget);
    expect(find.text('动态'), findsOneWidget);
    expect(controller.index, 0);

    await tester.tap(find.text('番剧'));
    await tester.pumpAndSettle();
    expect(selected, 2);
    expect(controller.index, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Filter tabs scale with large system text', (tester) async {
    final controller = TabController(length: 5, vsync: TestVSync());
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SizedBox(
            width: 320,
            height: 70,
            child: AtlasLibraryFilter(
              controller: controller,
              labels: const ['全部', '视频', '番剧', '音频', '动态'],
              onTap: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    for (final label in const ['全部', '视频', '番剧', '音频', '动态']) {
      expect(find.text(label), findsOneWidget);
    }
  });
}
