import 'dart:math' as math;

import 'package:PiliPlus/common/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Uses the actual viewport after horizontal padding, including in split view.
class HomeGrid extends StatelessWidget {
  const HomeGrid({
    super.key,
    required this.mode,
    required this.maxWidth,
    required this.itemCount,
    required this.itemBuilder,
    this.marker,
    this.refresh,
    this.loadMore,
    this.compact = false,
    this.titleLines = 2,
  });

  static const modes = ['自动', '单列', '双列'];
  final int mode, itemCount, titleLines;
  final double maxWidth;
  final int? marker;
  final bool compact;
  final VoidCallback? refresh, loadMore;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final gap = compact
            ? AppMetric.homeColumnGapCompact
            : AppMetric.homeColumnGap;
        final columns = switch (mode) {
          1 => 1,
          0 => (width / math.max(140.0, maxWidth)).ceil().clamp(1, 8).toInt(),
          _ => width < 260 ? 1 : 2,
        };
        final tileWidth = math.max(0.0, width - gap * (columns - 1)) / columns;
        final delegate = SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: gap,
          mainAxisSpacing: compact
              ? AppMetric.homeRowGapCompact
              : AppMetric.homeRowGap,
          mainAxisExtent:
              tileWidth * 9 / 16 +
              (compact
                  ? AppMetric.homeCardTopGapCompact
                  : AppMetric.homeCardTopGap) +
              (scaler.scale(AppMetric.cardTitleFontSize) *
                          AppMetric.cardTitleHeight)
                      .ceilToDouble() *
                  titleLines +
              math.max(
                AppMetric.homeAuthorMinHeight,
                (scaler.scale(AppMetric.authorSize) * AppMetric.authorHeight)
                    .ceilToDouble(),
              ) +
              AppMetric.homeCardBottomPad +
              .5,
        );
        Widget section(int start, int end) => SliverGrid(
          gridDelegate: delegate,
          delegate: SliverChildBuilderDelegate(
            (context, i) {
              final index = start + i;
              if (index >= itemCount - 2 * columns) loadMore?.call();
              return itemBuilder(context, index);
            },
            childCount: end - start,
            addAutomaticKeepAlives: false,
            addRepaintBoundaries: true,
          ),
        );
        final split = marker;
        if (split == null || split <= 0 || split >= itemCount) {
          return section(0, itemCount);
        }
        return SliverMainAxisGroup(
          slivers: [
            section(0, split),
            SliverToBoxAdapter(
              child: Row(
                children: [
                  const Expanded(child: Divider()),
                  Expanded(
                    flex: 4,
                    child: TextButton.icon(
                      key: const ValueKey('home-refresh-marker'),
                      onPressed: refresh,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text(
                        '上次看到这里 · 刷新',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
            ),
            section(split, itemCount),
          ],
        );
      },
    );
  }
}
