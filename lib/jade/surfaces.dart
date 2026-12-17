import 'dart:math' as math;

import 'package:PiliPlus/utils/feed_back.dart';

import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:material_ui/material_ui.dart';

class JadeHeader extends StatelessWidget {
  const JadeHeader({
    super.key,
    required this.avatar,
    required this.hint,
    required this.onSearch,
    required this.messages,
  });
  final Widget avatar, messages;
  final String hint;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final dark = c.brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            avatar,
            const SizedBox(width: 8),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Style.cardColor(theme),
                  borderRadius: Style.pillRadius,
                  border: Border.all(
                    color: c.outlineVariant,
                    width: AppMetric.cardBorderWidth,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: dark ? .22 : .04),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: Semantics(
                    button: true,
                    label: '搜索：$hint',
                    child: InkWell(
                      onTap: onSearch,
                      borderRadius: Style.pillRadius,
                      child: SizedBox(
                        height: 40,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppMetric.pagePaddingCompact,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                AppIcons.search,
                                size: 20,
                                color: c.primary,
                                semanticLabel: '搜索',
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  hint.isEmpty ? '搜索视频、作者或番剧' : hint,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.35,
                                    letterSpacing: 0,
                                    color: c.onSurfaceVariant,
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
            ),
            const SizedBox(width: 6),
            messages,
          ],
        ),
      ),
    );
  }
}

/// 悬浮式底部导航坞：略窄于屏幕的圆角卡片，带轻描边与柔和投影，
/// 选中项使用主色容器胶囊 + 品牌色文字。
class JadeDock extends StatelessWidget {
  const JadeDock({
    super.key,
    required this.index,
    required this.labels,
    required this.icons,
    required this.select,
    this.showLabels = true,
  });
  final int index;
  final List<String> labels;
  final List<Widget> icons;
  final ValueChanged<int> select;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final dark = c.brightness == Brightness.dark;
    final safe = MediaQuery.viewPaddingOf(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppMetric.dockMarginH + safe.left,
        0,
        AppMetric.dockMarginH + safe.right,
        AppMetric.dockMarginBottom + safe.bottom,
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppMetric.dockMaxWidth),
          child: SizedBox(
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Style.cardColor(theme),
                borderRadius: Style.dockRadius,
                border: Border.all(
                  color: c.outlineVariant,
                  width: AppMetric.cardBorderWidth,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: dark ? .42 : .10),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      for (int i = 0; i < labels.length; i++)
                        Expanded(
                          child: Semantics(
                            selected: i == index,
                            button: true,
                            label: labels[i],
                            child: InkWell(
                              onTap: () => select(i),
                              borderRadius: BorderRadius.circular(18),
                              splashColor: c.primary.withValues(alpha: .08),
                              highlightColor: c.primary.withValues(alpha: .04),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 180,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      width: showLabels ? 54 : 58,
                                      height: showLabels ? 30 : 34,
                                      decoration: BoxDecoration(
                                        color: i == index
                                            ? c.primaryContainer
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      alignment: Alignment.center,
                                      child: IconTheme(
                                        data: IconThemeData(
                                          size: AppMetric.navIconSize,
                                          color: i == index
                                              ? c.onPrimaryContainer
                                              : c.onSurfaceVariant,
                                        ),
                                        child: icons[i],
                                      ),
                                    ),
                                    if (showLabels) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        labels[i],
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: AppMetric.navLabelSize,
                                          height: 1.15,
                                          letterSpacing: 0,
                                          fontWeight: i == index
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                          color: i == index
                                              ? c.primary
                                              : c.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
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
  }
}

class JadeStory extends StatelessWidget {
  const JadeStory({
    super.key,
    required this.cover,
    required this.title,
    required this.author,
    required this.stats,
    required this.duration,
    required this.menu,
    required this.open,
    required this.hold,
    this.compact = false,
    this.titleLines = 2,
  });
  final bool compact;
  final int titleLines;
  final Widget cover, stats, menu;
  final String title, author, duration;
  final VoidCallback open, hold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final scaler = MediaQuery.textScalerOf(context);
    final titleHeight =
        (scaler.scale(AppMetric.cardTitleFontSize) * AppMetric.cardTitleHeight)
            .ceilToDouble() *
        titleLines;
    final authorHeight = math.max(
      AppMetric.homeAuthorMinHeight,
      (scaler.scale(AppMetric.authorSize) * AppMetric.authorHeight)
          .ceilToDouble(),
    );
    return DecoratedBox(
      // 仍用细描边 + 纯色卡片，不给每张滚动卡片加阴影或裁剪层，避免掉帧。
      decoration: Style.cardDecoration(c, color: Style.cardColor(theme)),
      child: Material(
        type: MaterialType.transparency,
        child: Semantics(
          button: true,
          label: '$title，$author',
          child: InkWell(
            borderRadius: Style.cardRadius,
            onTap: () {
              feedBack();
              open();
            },
            onLongPress: () {
              feedBack();
              hold();
            },
            onSecondaryTap: hold,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Style.imgRadius,
                  ),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        cover,
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [0.42, 1],
                              colors: [
                                Colors.transparent,
                                AppPalette.coverScrim,
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 8,
                          bottom: 6,
                          right: 8,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: DefaultTextStyle.merge(
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: AppMetric.coverStatFontSize,
                                        height: 1.25,
                                        fontWeight: FontWeight.w500,
                                        shadows: [
                                          Shadow(
                                            color: Color(0x66000000),
                                            blurRadius: 2,
                                          ),
                                        ],
                                      ),
                                      child: stats,
                                    ),
                                  ),
                                ),
                              ),
                              if (duration.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: .52),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    duration,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: AppMetric.coverStatFontSize,
                                      height: 1.25,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: .1,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppMetric.homeCardSidePad,
                    compact
                        ? AppMetric.homeCardTopGapCompact
                        : AppMetric.homeCardTopGap,
                    AppMetric.homeCardSidePad,
                    AppMetric.homeCardBottomPad,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: titleHeight,
                        child: Text(
                          title,
                          maxLines: titleLines,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: c.onSurface,
                            fontWeight: FontWeight.w600,
                            fontSize: AppMetric.cardTitleFontSize,
                            height: AppMetric.cardTitleHeight,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: authorHeight,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                author,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: c.onSurfaceVariant,
                                  fontSize: AppMetric.authorSize,
                                  height: AppMetric.authorHeight,
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                            menu,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class JadeLibrary extends StatelessWidget {
  const JadeLibrary({super.key, required this.entries});
  final List<({IconData icon, String title, VoidCallback? tap})> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppMetric.pagePaddingCompact,
        0,
        12,
        8,
      ),
      child: Material(
        color: Style.cardColor(theme),
        shape: Style.cardShape(c, radius: Style.sectionRadius),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: AppMetric.cardBorderWidth,
                  indent: 62,
                  endIndent: 16,
                  color: c.outlineVariant,
                ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                onTap: entries[i].tap,
                leading: Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.surfaceContainerHigh,
                    borderRadius: Style.mdRadius,
                  ),
                  child: Icon(
                    entries[i].icon,
                    color: c.onSurfaceVariant,
                    size: 20,
                  ),
                ),
                title: Text(
                  entries[i].title,
                  style: TextStyle(
                    fontSize: 15,
                    letterSpacing: 0,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                    color: c.onSurface,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Icon(
                  AppIcons.chevron,
                  size: 20,
                  color: c.onSurfaceVariant.withValues(alpha: .65),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class JadeAction extends StatelessWidget {
  const JadeAction({
    super.key,
    required this.art,
    required this.label,
    required this.active,
  });
  final Widget art, label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 44,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? c.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: art,
            ),
            const SizedBox(height: 3),
            label,
          ],
        ),
      ),
    );
  }
}
