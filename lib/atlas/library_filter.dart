import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:material_ui/material_ui.dart';

class AtlasLibraryFilter extends StatelessWidget {
  const AtlasLibraryFilter({
    super.key,
    required this.controller,
    required this.labels,
    required this.onTap,
    this.onLongTap,
  });
  final TabController? controller;
  final List<String> labels;
  final ValueChanged<int> onTap;
  final void Function(int index)? onLongTap;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final height = (MediaQuery.textScalerOf(context).scale(14) * 1.4 + 12)
        .clamp(48.0, double.infinity)
        .toDouble();
    return Material(
      color: Style.cardColor(theme),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: TabBar(
          controller: controller,
          onTap: (index) {
            feedBack();
            onTap(index);
          },
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          labelPadding: const EdgeInsets.symmetric(horizontal: 12),
          dividerHeight: 0,
          indicatorSize: TabBarIndicatorSize.label,
          indicator: UnderlineTabIndicator(
            borderSide: BorderSide(
              color: c.primary,
              width: 3,
            ),
            insets: const EdgeInsets.symmetric(horizontal: 12),
          ),
          labelColor: c.onSurface,
          unselectedLabelColor: c.onSurfaceVariant,
          overlayColor: WidgetStatePropertyAll(
            c.primary.withValues(alpha: .06),
          ),
          splashBorderRadius: BorderRadius.zero,
          labelStyle: const TextStyle(
            fontSize: 15,
            height: 1.4,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 14.5,
            height: 1.4,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
          ),
          tabs: [
            for (var index = 0; index < labels.length; index++)
              Semantics(
                button: true,
                selected: controller?.index == index,
                hint: onLongTap == null ? null : '长按管理标签',
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onLongPress: onLongTap == null
                      ? null
                      : () {
                          feedBack();
                          onLongTap!(index);
                        },
                  child: Tab(height: height, text: labels[index]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
