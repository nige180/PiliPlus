import 'package:material_ui/material_ui.dart'
    show BorderRadius, Radius, BoxConstraints, ButtonStyle, VisualDensity, Color;

abstract final class Style {
  /// 官方品牌粉（dimen: adgame_tag_main_color_type1 = #FF6699）
  static const brandsPink = Color(0xFFFF6699);

  /// 官方辅助蓝（链接、进度条 #00AEEC）
  static const brandBlue = Color(0xFF00AEEC);

  static const cardSpace = 8.0;

  /// 栅格竖向间距（官方列表两行卡片之间）
  static const gridGapY = 12.0;

  /// 页面底色（官方浅灰 #F6F7F8）
  static const pageBackground = Color(0xFFF6F7F8);

  /// 列表 / 卡片底色（官方纯白）
  static const cardSurface = Color(0xFFFFFFFF);
  static const safeSpace = 16.0;
  static const mdRadius = BorderRadius.all(imgRadius);
  static const imgRadius = Radius.circular(10);
  static const borderRadius6 = BorderRadius.all(.circular(6));
  static const aspectRatio = 16 / 10;
  static const aspectRatio16x9 = 16 / 9;
  static const aspectRatio3x4 = 3 / 4;
  static const imgMaxRatio = 2.6;
  static const bottomSheetRadius = BorderRadius.vertical(top: .circular(18));
  static const dialogFixedConstraints = BoxConstraints.tightFor(width: 420);
  static const topBarHeight = 52.0;
  static const buttonStyle = ButtonStyle(
    visualDensity: VisualDensity(horizontal: -2, vertical: -1.25),
    tapTargetSize: .shrinkWrap,
  );
  static const placeHolder = '\uFFFC';
}
