import 'package:material_ui/material_ui.dart'
    show BorderRadius, Radius, BoxConstraints, ButtonStyle, VisualDensity, Color;

abstract final class Style {
  /// 官方品牌粉（dimen: adgame_tag_main_color_type1 = #FF6699）
  static const brandsPink = Color(0xFFFF6699);

  /// 官方辅助蓝（链接、进度条 #00AEEC）
  static const brandBlue = Color(0xFF00AEEC);

  static const cardSpace = 4.0;

  /// 栅格竖向间距（官方列表两行卡片之间）
  static const gridGapY = 4.0;

  /// 页面底色：官方中性浅灰（不偏蓝），白卡压在上面靠明度分界
  static const pageBackground = Color(0xFFF4F5F7);

  /// 列表 / 卡片底色（官方纯白）
  static const cardSurface = Color(0xFFFFFFFF);

  /// 卡片极细描边，白卡压在浅灰底上不糊
  static const cardHairline = Color(0x12000000);

  /// 列表左右页边距（官方双列左右留白 ≈8）
  static const double listPadding = 4.0;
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
