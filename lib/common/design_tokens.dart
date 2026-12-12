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

/// 全部尺寸的换算基准（务必牢记，避免再次算错）：
///
/// 参考截图 1440x3168，**设备 dpr = 4.0**，逻辑宽 360dp。
/// 该结论由三处独立测量交叉验证：
///   卡片列间隙 15px / 4 = 3.75dp ≈ 4dp
///   页面左右边距 15px / 4 = 3.75dp ≈ 4dp
///   封面高度 233px / 4 = 58.25dp，且 175dp / 3 = 58.2dp（当时设的 3:1）
/// 因此：**dp = 截图像素 / 4.0**，不要再乘 1.24、不要再除 4.34。
abstract final class AppMetric {
  // ---------- 通用间距 ----------
  /// 列表网格间距。官方实测列间 15px / 4 = 3.75dp，取 4
  static const gridGap = 4.0;

  /// 网格外侧页边距（官方实测 15px / 4 = 3.75dp）
  static const gridPadding = 4.0;

  /// 卡片圆角：官方 source 里 ad_cover_round_radius / fav_cover_radius 是 4~6dip
  static const cardRadius = 6.0;

  // ---------- 首页双列卡片 ----------
  /// 封面比例。官方实测：卡片宽 692px、封面高 538px，692/538 = **1.286**。
  /// 注意：早前误判成 3:1（导致封面被压扁、画面裁切严重），也误判过 1.94。
  /// 官方真实值接近 4:3，取值 1.29。
  static const coverAspect = 1.29;

  /// 文字区高度（标题 + UP 行）。官方实测 322px / 4 = **80.5dp**。
  ///
  /// 重要：这个值在 SliverGridDelegateWithExtentAndRatio 里是
  /// **叠加在封面高度之上**的，不是卡片总高。详见 lib/utils/grid.dart。
  static const cardTextArea = 80.5;

  /// 文字区左右/上下内边距。
  /// 官方实测：文字区上留白 49px/4 = 12.25dp，下留白同样 12.25dp。
  static const cardTextPadH = 6.0;
  static const cardTextPadV = 12.0;

  /// 标题（两行满）与 UP 行之间的间距。
  /// 官方实测 61px/4 = 15.25dp 减去字形自身留白 ≈ 7.5dp。
  static const cardTitleGap = 7.5;

  /// 卡片标题字号（官方 resources.arsc text_size_title = 15sp，实测字形 52px/4 = 13dp）
  static const cardTitleFontSize = 14.0;

  /// 卡片标题行高倍率（官方基线间距 75px/4 = 18.75dp，14sp × 1.34 ≈ 18.8）
  static const cardTitleHeight = 1.34;

  // ---------- 横卡封面（相关推荐 / 收藏 / 历史 等横向列表）----------
  /// 官方 resources.arsc：detail_recommend_cover_width = 128dip，
  /// detail_recommend_cover_height = 72dip。固定尺寸，不随比例变化。
  static const hCardCoverWidth = 128.0;
  static const hCardCoverHeight = 72.0;

  // ---------- UP 徽章尺寸 ----------
  /// 官方截图原生分辨率实测 54x46px / 4 = **13.5 x 11.5dp**，
  /// 圆角约 3dp、描边 1dp。灰色空心框 + 灰字，框内透明。
  static const upBadgeHeight = 11.5;
  static const upBadgeRadius = 3.0;
  static const upBadgeBorderWidth = 1.0;
  static const upBadgeFontSize = 7.0;
  static const upBadgePadH = 3.0;
  static const upBadgePadV = 0.0;

  /// 封面底部统计行（播放 / 弹幕 / 时长）字号
  static const coverStatFontSize = 10.0;

  /// 封面底部统计行距封面底边、左右边的内缩
  static const coverStatInset = 5.0;

  // ---------- 底部导航 ----------
  /// 导航栏内容区高度（不含系统手势区）。
  /// 官方 resources.arsc：bottom_navigation_height / bottom_tab_height = **48dip**
  static const navBarHeight = 48.0;

  /// 导航图标尺寸。官方 arsc design_bottom_navigation_icon_size = **24dip**，
  /// 实测字形 76x67px / 4 = 19 x 16.75dp（占 24dp 盒的 79%，Material 图标典型填充率）
  static const navIconSize = 24.0;

  /// 导航文字尺寸。官方 arsc 是 12sp，但实测字形高 38px / 4 = 9.5dp ≈ 10sp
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

  // ---------- 全屏底栏：弹幕输入胶囊 ----------
  /// 官方弹幕胶囊高 36dp（截图实测 ~144px / dpr4）
  static const fsDanmakuBarHeight = 36.0;

  /// 胶囊内左右内边距（官方文字距胶囊左边缘约 14dp）
  static const fsDanmakuBarPadH = 14.0;

  /// 胶囊内提示文字字号
  static const fsDanmakuBarFontSize = 13.0;

  // ---------- 全屏底栏：字幕 / 倍速 / 清晰度 纯文字按钮 ----------
  /// 官方这三个是纯文字，字号约 13dp、字重常规
  static const fsTextActionFontSize = 13.0;

  /// 文字按钮水平内边距（官方按钮之间间距较紧）
  static const fsTextActionPadH = 8.0;

  /// 文字按钮垂直内边距，撑到可点击高度又不撑高底部栏
  static const fsTextActionPadV = 8.0;

  /// 播放器控制栏图标大小
  static const fsBarIconSize = 20.0;

  /// 弹幕输入条高度
  static const dmBarHeight = 36.0;
}
