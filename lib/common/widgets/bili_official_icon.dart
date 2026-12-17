import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/widgets/bili_icon.dart';
import 'package:material_ui/material_ui.dart';

/// 视频详情页同款 B 站官方矢量图标在全局的统一入口。
///
/// 全局所有「点赞 / 投币 / 收藏 / 分享 / 评论 / 更多」等动作图标都走这里，
/// 点击时直接使用 [BiliPath] 的官方矢量路径，保证各页面图标形状、比例、
/// 实心风格与视频详情页保持一致；其他功能图标仍回退到 [AppIcons]。
class BiliOfficialIcon extends StatelessWidget {
  const BiliOfficialIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
    this.flipY = false,
    this.quarterTurns = 0,
    this.shadows,
  });

  final IconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;
  final bool flipY;
  final int quarterTurns;
  final List<Shadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final spec = biliSpecFor(icon);
    final iconTheme = IconTheme.of(context);
    final effectiveSize = size ?? iconTheme.size ?? 24;
    final effectiveColor = color ?? iconTheme.color;
    Widget child;
    if (spec == null) {
      child = Icon(
        icon,
        size: effectiveSize,
        color: effectiveColor,
        semanticLabel: semanticLabel,
        shadows: shadows,
      );
    } else {
      child = BiliIcon(
        spec.path,
        viewBox: spec.viewBox,
        size: effectiveSize,
        color: effectiveColor,
        semanticLabel: semanticLabel,
        flipY: flipY,
        shadows: shadows,
      );
    }
    if (quarterTurns != 0) {
      child = RotatedBox(quarterTurns: quarterTurns, child: child);
    }
    return child;
  }
}

class BiliOfficialSpec {
  const BiliOfficialSpec(this.path, this.viewBox, {this.flipY = false});

  final String path;
  final double viewBox;
  final bool flipY;
}

/// 语义动作图标到视频详情页官方矢量路径的映射表。
BiliOfficialSpec? biliSpecFor(IconData icon) {
  if (icon == AppIcons.like ||
      icon == AppIcons.likeActive) {
    return const BiliOfficialSpec(BiliPath.like, BiliViewBox.like);
  }
  if (icon == AppIcons.coin || icon == AppIcons.coinActive) {
    return const BiliOfficialSpec(BiliPath.coin, BiliViewBox.coin);
  }
  if (icon == AppIcons.favorite ||
      icon == AppIcons.favoriteActive ||
      icon == AppIcons.favoriteBorder) {
    return const BiliOfficialSpec(BiliPath.fav, BiliViewBox.fav);
  }
  if (icon == AppIcons.share) {
    return const BiliOfficialSpec(BiliPath.share, BiliViewBox.share);
  }
  if (icon == AppIcons.comment || icon == AppIcons.commentFilled) {
    return const BiliOfficialSpec(BiliPath.commentLine, BiliViewBox.std22);
  }
  if (icon == AppIcons.more || icon == AppIcons.moreVert) {
    return const BiliOfficialSpec(BiliPath.more, BiliViewBox.more);
  }
  if (icon == AppIcons.thumbDown || icon == AppIcons.thumbDownActive) {
    return const BiliOfficialSpec(BiliPath.thumbUpLine, BiliViewBox.thumb22, flipY: true);
  }
  return null;
}
