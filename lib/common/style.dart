import 'package:PiliPlus/common/design_tokens.dart';
import 'package:material_ui/material_ui.dart'
    show
        BorderRadius,
        BorderSide,
        BoxConstraints,
        ButtonStyle,
        ColorScheme,
        Radius,
        RoundedRectangleBorder,
        VisualDensity;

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

  /// 首页双列封面比例：与推荐页网格使用同一比例
  static const aspectRatio = AppMetric.coverAspect;
  static const aspectRatio16x9 = 16 / 9;
  static const aspectRatio3x4 = 3 / 4;
  static const imgMaxRatio = 2.6;
  static const controlRadius = BorderRadius.all(
    Radius.circular(AppMetric.controlRadius),
  );
  static const bottomSheetRadius = BorderRadius.vertical(
    top: .circular(AppMetric.sheetRadius),
  );
  static const dialogFixedConstraints = BoxConstraints.tightFor(width: 420);

  /// 顶栏高度：引用统一令牌，避免两处各写一个值
  static const topBarHeight = AppMetric.topBarHeight;
  static const buttonStyle = ButtonStyle(
    visualDensity: VisualDensity(horizontal: -2, vertical: -1.25),
    tapTargetSize: .shrinkWrap,
  );
  static const placeHolder = '\uFFFC';

  /// Every card uses the same thin outline in light and dark themes.
  static RoundedRectangleBorder cardShape(
    ColorScheme colorScheme, {
    BorderRadius radius = cardRadius,
  }) => RoundedRectangleBorder(
    borderRadius: radius,
    side: BorderSide(
      color: colorScheme.outlineVariant,
      width: AppMetric.cardBorderWidth,
    ),
  );
}
