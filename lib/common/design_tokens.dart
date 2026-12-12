import 'package:material_ui/material_ui.dart' show Color;

/// 全 App 统一的设计令牌。
///
/// 所有颜色与尺寸只在这里定义，调用点一律引用这里的常量，
/// 避免出现「同一个图标在不同页面大小不一」「改了一处漏了另一处」的问题。
///
/// 数值来源：bilibili 9.23.0 官方安装包 resources.arsc 的 Ga* 中性色阶，
/// 以及官方首页 / 全屏播放截图的实际测量值。
abstract final class AppPalette {
  // ---------- 品牌色（官方 Brand_pink）----------
  static const brandLight = Color(0xFFFF6699);
  static const brandDark = Color(0xFFD44E7D);

  // ---------- 页面 / 卡片 / 导航 三层 ----------
  /// 页面底色（官方 Ga0）：灰，卡片浮在上面
  static const pageLight = Color(0xFFF6F7F8);
  static const pageDark = Color(0xFF101011);

  /// 卡片、导航栏、搜索框底色：纯白（夜间为深灰）
  static const cardLight = Color(0xFFFFFFFF);
  static const cardDark = Color(0xFF1E2022);

  // ---------- 文字（官方 Ga 阶）----------
  /// 一级：标题、正文
  static const text1Light = Color(0xFF18191C);
  static const text1Dark = Color(0xFFE7E9EB);

  /// 二级：UP 主名、辅助信息
  static const text2Light = Color(0xFF61666D);
  static const text2Dark = Color(0xFFA2A7AE);

  /// 三级：播放量、弹幕数、时长等计数
  static const text3Light = Color(0xFF9499A0);
  static const text3Dark = Color(0xFF757A81);

  /// 分割线 / 描边（官方 Ga2）
  static const lineLight = Color(0xFFE3E5E7);
  static const lineDark = Color(0xFF2F3134);

  /// 封面上的半透明黑底（时长、播放量的压暗衬底）
  static const coverScrim = Color(0x66000000);
}

/// 三连图标的尺寸，详情页与全屏各一档，统一定义避免各写各的。
abstract final class AppTypographyIconSize {
  /// 详情页三连行图标（计数级，不抢标题视线）
  static const detailAction = 20.0;

  /// 详情页图标的方形占位
  static const detailBox = 24.0;
}

abstract final class AppMetric {
  // ---------- 通用间距 ----------
  /// 列表网格间距（上下左右统一 4px）
  static const gridGap = 4.0;

  /// 卡片圆角（官方 12）
  static const cardRadius = 12.0;

  // ---------- 首页双列卡片 ----------
  /// 封面比例。官方实测 559:420 ≈ 4:3
  static const coverAspect = 4 / 3;

  /// 文字区高度（标题 + UP 行）
  static const cardTextArea = 84.0;

  /// 封面底部统计行（播放 / 弹幕 / 时长）字号
  static const coverStatFontSize = 10.0;

  /// 封面底部统计行距封面底边、左右边的内缩
  static const coverStatInset = 5.0;

  // ---------- 底部导航 ----------
  /// 导航栏内容区高度（不含系统手势区）
  static const navBarHeight = 48.0;

  /// 导航图标尺寸
  static const navIconSize = 22.0;

  /// 导航文字尺寸
  static const navLabelSize = 10.0;

  // ---------- 顶部栏 ----------
  static const topBarHeight = 52.0;

  /// 顶栏头像直径
  static const topAvatarSize = 34.0;

  // ---------- 全屏播放器 ----------
  /// 顶栏 / 底栏按钮的点击区
  static const fsBtnWidth = 44.0;
  static const fsBtnHeight = 40.0;

  /// 三连等功能图标在全屏下的大小（统一，不允许各写各的）
  static const fsActionIconSize = 24.0;

  /// 播放器控制栏图标大小
  static const fsBarIconSize = 20.0;

  /// 弹幕输入条高度
  static const dmBarHeight = 36.0;
}
