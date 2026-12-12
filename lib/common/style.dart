import 'package:PiliPlus/common/design_tokens.dart';
import 'package:material_ui/material_ui.dart'
    show BorderRadius, Radius, BoxConstraints, ButtonStyle, VisualDensity;

abstract final class Style {
  /// 列表卡片的通用间距，对齐官方首页双列
  static const cardSpace = AppMetric.gridGap;
  /// 首页双列视频流间距（与 cardSpace 一致）
  static const homeGridSpace = AppMetric.gridGap;
  /// 网格外侧页边距
  static const homeGridPadding = AppMetric.gridPadding;
  static const safeSpace = 12.0;
  static const mdRadius = BorderRadius.all(imgRadius);
  /// 图片/卡片统一圆角
  static const imgRadius = Radius.circular(AppMetric.cardRadius);
  static const borderRadius6 = BorderRadius.all(.circular(6));
  /// 卡片统一圆角
  static const cardRadius = BorderRadius.all(.circular(AppMetric.cardRadius));
  /// 首页双列封面比例：官方实测 563:185 ≈ 3:1 扁长条，走统一令牌
  static const aspectRatio = AppMetric.coverAspect;
  static const aspectRatio16x9 = 16 / 9;
  static const aspectRatio3x4 = 3 / 4;
  static const imgMaxRatio = 2.6;
  static const bottomSheetRadius = BorderRadius.vertical(top: .circular(18));
  static const dialogFixedConstraints = BoxConstraints.tightFor(width: 420);
  /// 顶栏高度：引用统一令牌，避免两处各写一个值
  static const topBarHeight = AppMetric.topBarHeight;
  static const buttonStyle = ButtonStyle(
    visualDensity: VisualDensity(horizontal: -2, vertical: -1.25),
    tapTargetSize: .shrinkWrap,
  );
  static const placeHolder = '\uFFFC';
}
