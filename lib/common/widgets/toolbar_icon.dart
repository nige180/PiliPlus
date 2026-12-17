import 'package:PiliPlus/common/app_icons.dart';
import 'package:material_ui/material_ui.dart';

/// 全局统一的详情页三连 / 播放器工具栏图标。
///
/// 全部映射到 [AppIcons]（Material 图标体系），不再混用自绘矢量路径，
/// 保证详情页、评论区、全屏播放器的描边粗细、圆角与选中态一致。
enum ToolbarIconType {
  like(AppIcons.likeActive),
  coin(AppIcons.coinActive),
  fav(AppIcons.favoriteActive),
  share(AppIcons.share),
  more(AppIcons.moreVert),

  likeLine(AppIcons.like),
  likeFill(AppIcons.likeActive),
  coinLine(AppIcons.coin),
  starLine(AppIcons.favorite),
  starFill(AppIcons.favoriteActive),
  shareLine(AppIcons.share),
  commentLine(AppIcons.comment);

  const ToolbarIconType(this.iconData);

  final IconData iconData;

  /// 选中/未选中两态：未选中走线条，选中走实心
  ToolbarIconType resolve(bool selected) {
    return switch (this) {
      .likeLine || .likeFill => selected ? .likeFill : .likeLine,
      .starLine || .starFill => selected ? .starFill : .starLine,
      _ => this,
    };
  }
}

class ToolbarIcon extends StatelessWidget {
  const ToolbarIcon(
    this.type, {
    super.key,
    this.size = 24,
    this.color,
    this.semanticLabel,
  });

  final ToolbarIconType type;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Icon(
      type.iconData,
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
  }
}
