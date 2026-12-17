import 'package:PiliPlus/atlas/player/controls.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/widgets/custom_arc.dart';
import 'package:PiliPlus/common/widgets/bili_official_icon.dart';
import 'package:PiliPlus/common/widgets/toolbar_icon.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

class ActionItem extends StatelessWidget {
  const ActionItem({
    super.key,
    required this.icon,
    this.selectIcon,
    this.toolbarIcon,
    this.onTap,
    this.onLongPress,
    this.text,
    this.selectStatus = false,
    required this.semanticsLabel,
    this.expand = true,
    this.animation,
    this.onStartTriple,
    this.onCancelTriple,
    this.iconQuarterTurns = 0,
  }) : assert(!selectStatus || selectIcon != null || toolbarIcon != null),
       _isThumbsUp = onStartTriple != null;

  final Widget icon;
  final Widget? selectIcon;

  /// 官方矢量图标；提供时优先于 [icon] / [selectIcon]
  final ToolbarIconType? toolbarIcon;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? text;
  final bool selectStatus;
  final String semanticsLabel;
  final bool expand;
  final Animation<double>? animation;
  final VoidCallback? onStartTriple;
  final void Function([bool])? onCancelTriple;
  final int iconQuarterTurns;
  final bool _isThumbsUp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    late final primary = !expand && colorScheme.isLight
        ? colorScheme.inversePrimary
        : colorScheme.primary;
    // 详情页三连行 24dp（计数级）；全屏播放控件统一取令牌 fsActionIconSize
    final iconSize = expand
        ? AppTypographyIconSize.detailAction
        : AppMetric.fsActionIconSize;
    final explicitColor = switch (icon) {
      Icon(:final color) => color,
      BiliOfficialIcon(:final color) => color,
      _ => null,
    };
    final iconColor = selectStatus
        ? primary
        : explicitColor ?? (expand ? colorScheme.outline : Colors.white);
    // 官方矢量图标（点赞/投币/收藏/分享）优先；
    // 官方三连图标本身即为实心 + 负形，激活态同样使用同一图形，仅换色。
    Widget child = toolbarIcon != null
        ? ToolbarIcon(
            toolbarIcon!,
            size: iconSize,
            color: iconColor,
            semanticLabel: semanticsLabel,
          )
        : IconTheme.merge(
            data: IconThemeData(color: iconColor, size: iconSize),
            child: selectStatus ? (selectIcon ?? icon) : icon,
          );
    if (iconQuarterTurns != 0) {
      child = RotatedBox(quarterTurns: iconQuarterTurns, child: child);
    }

    if (animation != null) {
      child = Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: animation!,
            builder: (context, child) =>
                Arc(size: 26, color: primary, progress: -animation!.value),
          ),
          child,
        ],
      );
    }
    child = SizedBox.square(
      dimension: expand
          ? AppTypographyIconSize.detailBox
          : AppMetric.fsBtnHeight - 10,
      child: Center(child: child),
    );

    child = Semantics(
      button: true,
      selected: selectStatus,
      label: semanticsLabel,
      child: Material(
        type: .transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppMetric.bubbleRadius),
          onTap: _isThumbsUp || onTap == null
              ? null
              : () {
                  feedBackSelection();
                  onTap!();
                },
          onLongPress: _isThumbsUp || onLongPress == null
              ? null
              : () {
                  feedBackLongPress(context);
                  onLongPress!();
                },
          onSecondaryTap: PlatformUtils.isMobile || _isThumbsUp
              ? null
              : onLongPress,
          onTapDown: _isThumbsUp
              ? (_) {
                  feedBackSelection();
                  onStartTriple!();
                }
              : null,
          onTapUp: _isThumbsUp ? (_) => onCancelTriple!(true) : null,
          onTapCancel: _isThumbsUp ? onCancelTriple : null,
          child: expand
              ? AtlasReaction(
                  art: child,
                  label: _buildText(theme),
                  active: selectStatus,
                )
              : child,
        ),
      ),
    );
    return expand ? Expanded(child: child) : child;
  }

  Widget _buildText(ThemeData theme) {
    final hasText = text != null;
    final child = Text(
      hasText ? text! : '-',
      key: hasText ? ValueKey(text!) : null,
      maxLines: 1,
      softWrap: false,
      style: TextStyle(
        color: selectStatus
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurfaceVariant,
        fontSize: AppTextSize.label,
        fontWeight: selectStatus ? FontWeight.w600 : FontWeight.w400,
        letterSpacing: 0,
        height: 1.3,
      ),
    );
    if (hasText) {
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: child,
      );
    }
    return child;
  }
}
