import 'package:PiliPlus/common/widgets/bili_icon.dart';
import 'package:material_ui/material_ui.dart';

/// 官方 B 站三连 / 工具栏图标。
///
/// 矢量路径取自 bilibili 官方网页播放页，与官方 App 的图标语言一致
/// （实心填充 + 路径内部负形镂空）。原 FontAwesome 的字母 B 等图标已由此替代。
///
/// 直接走 `BiliIcon`（Path.parse + CustomPaint），不依赖图标字体，
/// 因此不会出现「字体缺字形显示成字母」「SVG 解析失败画不出来」的问题。
enum ToolbarIconType {
  like(BiliPath.like, BiliViewBox.like),
  coin(BiliPath.coin, BiliViewBox.coin),
  fav(BiliPath.fav, BiliViewBox.fav),
  share(BiliPath.share, BiliViewBox.share),
  more(BiliPath.more, BiliViewBox.more);

  const ToolbarIconType(this.path, this.viewBox);

  final String path;
  final double viewBox;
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
    return BiliIcon(
      type.path,
      viewBox: type.viewBox,
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
  }
}
