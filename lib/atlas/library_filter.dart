import 'package:PiliPlus/common/design_tokens.dart';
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
      color: theme.canvasColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: TabBar(
          controller: controller,
          onTap: (index) {
            feedBack();
            onTap(index);
          },
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          padding: const EdgeInsets.symmetric(
            horizontal: AppMetric.pagePaddingCompact,
          ),
          labelPadding: const EdgeInsets.symmetric(horizontal: 14),
          dividerHeight: 0,
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorPadding: const EdgeInsets.symmetric(
            horizontal: 3,
            vertical: 4,
          ),
          indicator: BoxDecoration(
            color: c.primaryContainer,
            borderRadius: BorderRadius.circular(AppMetric.pillRadius),
          ),
          labelColor: c.onPrimaryContainer,
          unselectedLabelColor: c.onSurfaceVariant,
          labelStyle: const TextStyle(
            fontSize: 14,
            height: 1.4,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 14,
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
