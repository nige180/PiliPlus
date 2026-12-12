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
  /// 页面底色：比官方 #F6F7F9 再深一档，让白卡片能浮起来
  static const pageLight = Color(0xFFF1F2F3);
  static const pageDark = Color(0xFF0E0F10);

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

  /// 分割线 / 描边：比官方 Ga2 #E3E5E7 加深，保证在浅灰底上看得见
  static const lineLight = Color(0xFFDBDEE3);
  static const lineDark = Color(0xFF33363B);

  /// 嵌套区块（评论回复、引用块）的背景，官方是中性浅灰，不能带任何色相
  static const nestedLight = Color(0xFFF4F5F7);
  static const nestedDark = Color(0xFF24262A);

  /// 输入条 / 搜索框底
  static const fieldLight = Color(0xFFF1F2F4);
  static const fieldDark = Color(0xFF26282C);

  /// 封面上的半透明黑底（时长、播放量的压暗衬底）
  static const coverScrim = Color(0x66000000);

  // ---------- UP 徽章 ----------
  /// 官方截图超放大取样：**灰色圆角空心框 + 灰字，框内透明**。
  /// 描边/字色 #969799（与作者名同阶灰），不是粉色。
  /// 全站 UP 标只用这一组，不允许任何页面自己写颜色。
  static const upBorderLight = Color(0xFF969799);
  static const upTextLight = Color(0xFF969799);
  static const upBorderDark = Color(0xFF9A9DA2);
  static const upTextDark = Color(0xFF9A9DA2);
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
  /// 列表网格间距。官方截图实测：列间 12px、页边距 13px，
  /// 按 dpr 2.75 换算 ≈ 4.4dp / 4.7dp，统一取 4
  static const gridGap = 4.0;

  /// 网格外侧页边距
  static const gridPadding = 4.0;

  /// 卡片圆角：官方观感比 12 更收敛，取 8
  static const cardRadius = 8.0;

  // ---------- 首页双列卡片 ----------
  /// 封面比例。官方截图实测 563:185 ≈ 3:1 扁长条（不是 4:3）
  static const coverAspect = 3 / 1;

  /// 文字区高度（标题 + UP 行）。官方实测 324px / 2.75 ≈ 118dp
  static const cardTextArea = 118.0;

  /// 文字区左右/上下内边距
  static const cardTextPadH = 6.0;
  static const cardTextPadV = 5.0;

  /// 标题与 UP 行之间的固定间距（不留弹性空白）
  static const cardTitleGap = 4.0;

  // ---------- UP 徽章尺寸 ----------
  /// 官方截图超放大实测 42x27px / 2.75 ≈ 15.3 x 9.8dp，圆角约 3dp，线宽约 1dp
  static const upBadgeHeight = 15.0;
  static const upBadgeRadius = 3.0;
  static const upBadgeBorderWidth = 1.0;
  static const upBadgeFontSize = 8.0;
  static const upBadgePadH = 3.0;
  static const upBadgePadV = 0.0;

  /// 封面底部统计行（播放 / 弹幕 / 时长）字号
  static const coverStatFontSize = 10.0;

  /// 封面底部统计行距封面底边、左右边的内缩
  static const coverStatInset = 5.0;

  // ---------- 底部导航 ----------
  /// 导航栏内容区高度（不含系统手势区）
  static const navBarHeight = 44.0;

  /// 导航图标尺寸
  static const navIconSize = 20.0;

  /// 导航文字尺寸
  static const navLabelSize = 10.0;

  // ---------- 顶部栏 ----------
  static const topBarHeight = 44.0;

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
