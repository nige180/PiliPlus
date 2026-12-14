import 'package:PiliPlus/atlas/inbox.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Compact inbox toolbar keeps the last action reachable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    int selected = -1;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            leading: const BackButton(),
            titleSpacing: 12,
            title: const AtlasInboxTitle(),
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.person_outline),
              ),
              AtlasInboxTools(
                children: [
                  for (int i = 0; i < 7; i++)
                    IconButton(
                      key: ValueKey(i),
                      onPressed: () => selected = i,
                      icon: const Icon(Icons.mail_outline),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byKey(const ValueKey(0))).width,
      greaterThanOrEqualTo(48),
    );
    final title = tester.getRect(find.text('消息'));
    expect(
      title.right,
      lessThanOrEqualTo(tester.getRect(find.byType(AtlasInboxTools)).left),
    );
    await tester.drag(find.byType(AtlasInboxTools), const Offset(-360, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey(6)));
    await tester.pumpAndSettle();
    expect(selected, 6);
    expect(tester.getRect(find.text('消息')), title);
    expect(tester.takeException(), isNull);
  });
}
