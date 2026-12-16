import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/app_surfaces.dart';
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
    final c = Theme.of(context).colorScheme;
    final height = (MediaQuery.textScalerOf(context).scale(14) * 1.4 + 12)
        .clamp(36.0, double.infinity)
        .toDouble();
    return Material(
      color: context.surfaces.page,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: TabBar(
          controller: controller,
          onTap: onTap,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          labelPadding: const EdgeInsets.symmetric(horizontal: 14),
          dividerHeight: 0,
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorPadding: const EdgeInsets.symmetric(
            horizontal: 3,
            vertical: 4,
          ),
          indicator: BoxDecoration(
            color: c.primaryContainer,
            borderRadius: BorderRadius.circular(AppMetric.controlRadius),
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
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onLongPress: onLongTap == null ? null : () => onLongTap!(index),
                child: Tab(height: height + 12, text: labels[index]),
              ),
          ],
        ),
      ),
    );
  }
}
