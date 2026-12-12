import 'package:PiliPlus/common/widgets/bili_icon.dart';
import 'package:material_ui/material_ui.dart';

/// 官方 B 站三连 / 工具栏图标。
///
/// 矢量路径全部取自官方 APK 的 `res/drawable/*.xml`（或官方网页播放页），
/// 与官方 App 的图标语言完全一致：详情页用实心，播放器未选中时用线条。
///
/// 直接走 `BiliIcon`（Path.parse + CustomPaint），不依赖图标字体，
/// 因此不会出现「字体缺字形显示成字母」「SVG 解析失败画不出来」的问题。
enum ToolbarIconType {
  /// 详情页三连行：官方是实心填充
  like(BiliPath.like, BiliViewBox.like),
  coin(BiliPath.coin, BiliViewBox.coin),
  fav(BiliPath.fav, BiliViewBox.fav),
  share(BiliPath.share, BiliViewBox.share),
  more(BiliPath.more, BiliViewBox.more),

  // ---------- 官方播放器线条版（官方 APK res/drawable，24 网格）----------
  likeLine(BiliPath.likeLine, BiliViewBox.std24),
  likeFill(BiliPath.likeFill, BiliViewBox.std24),
  coinLine(BiliPath.coinLine, BiliViewBox.std24),
  starLine(BiliPath.starLine, BiliViewBox.std24),
  starFill(BiliPath.starFill, BiliViewBox.std24),
  shareLine(BiliPath.shareLine, BiliViewBox.std24),
  commentLine(BiliPath.commentLine, BiliViewBox.std22);

  const ToolbarIconType(this.path, this.viewBox);

  final String path;
  final double viewBox;

  /// 选中/未选中两态：官方播放器未选中走线条，选中走实心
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
    return BiliIcon(
      type.path,
      viewBox: type.viewBox,
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
  }
}
