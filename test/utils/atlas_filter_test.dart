import 'package:PiliPlus/atlas/library_filter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Filter tabs expose scalable labels and report taps', (
    tester,
  ) async {
    var selected = -1;
    final controller = TabController(length: 5, vsync: TestVSync());
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: AtlasLibraryFilter(
                controller: controller,
                labels: const ['全部', '视频', '番剧', '音频', '动态'],
                onTap: (index) => selected = index,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('全部'), findsOneWidget);
    expect(find.text('动态'), findsOneWidget);
    expect(tester.getSize(find.byType(TabBar)).height, greaterThan(40));
    await tester.tap(find.text('番剧'));
    await tester.pumpAndSettle();
    expect(selected, 2);
    expect(controller.index, 2);
  });

  testWidgets('Filter indicator stays compact on a standard phone', (
    tester,
  ) async {
    final controller = TabController(length: 5, vsync: TestVSync());
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 360,
          child: AtlasLibraryFilter(
            controller: controller,
            labels: const ['全部', '视频', '番剧', '音频', '动态'],
            onTap: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    const bar = tester.getRect(find.byType(TabBar));
    const first = tester.getRect(find.text('全部'));
    expect(bar.height, lessThanOrEqualTo(48));
    expect(bar.width, greaterThanOrEqualTo(first.width - 8));
    expect(controller.index, 0);
    expect(tester.takeException(), isNull);
  });
}
