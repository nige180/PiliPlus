import 'package:material_ui/material_ui.dart'
    show BorderRadius, Radius, BoxConstraints, ButtonStyle, VisualDensity;

abstract final class Style {
  /// 列表卡片的通用间距，对齐官方首页双列：上下左右均 4px
  static const cardSpace = 6.0;
  /// 首页双列视频流间距（与 cardSpace 一致）
  static const homeGridSpace = cardSpace;
  static const safeSpace = 12.0;
  static const mdRadius = BorderRadius.all(imgRadius);
  /// 图片/卡片统一圆角（官方 12）
  static const imgRadius = Radius.circular(8);
  static const borderRadius6 = BorderRadius.all(.circular(6));
  /// 卡片统一圆角
  static const cardRadius = BorderRadius.all(.circular(8));
  /// 首页双列封面比例。官方实测 559:420 ≈ 4:3（封面更高、信息区更矮）
  static const aspectRatio = 4 / 3;
  static const aspectRatio16x9 = 16 / 9;
  static const aspectRatio3x4 = 3 / 4;
  static const imgMaxRatio = 2.6;
  static const bottomSheetRadius = BorderRadius.vertical(top: .circular(18));
  static const dialogFixedConstraints = BoxConstraints.tightFor(width: 420);
  /// 顶栏高度：引用统一令牌，避免两处各写一个值
  static const topBarHeight = 44.0;
  static const buttonStyle = ButtonStyle(
    visualDensity: VisualDensity(horizontal: -2, vertical: -1.25),
    tapTargetSize: .shrinkWrap,
  );
  static const placeHolder = '\uFFFC';
}
