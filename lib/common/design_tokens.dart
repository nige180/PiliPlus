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
  static const pageLight = Color(0xFFF6F6F6);
  static const pageDark = Color(0xFF101012);

  /// 卡片、导航栏、搜索框底色：纯白（夜间为深灰）
  static const cardLight = Color(0xFFFFFFFF);
  static const cardDark = Color(0xFF19191B);

  // ---------- 文字（官方 Ga 阶）----------
  /// 一级：标题、正文
  static const text1Light = Color(0xFF18191C);
  static const text1Dark = Color(0xFFE7E9EB);

  /// 二级：UP 主名、辅助信息
  static const text2Light = Color(0xFF61666D);
  static const text2Dark = Color(0xFFA2A7AE);

  /// 三级：播放量、弹幕数、时长等计数
  static const text3Light = Color(0xFF696F79);
  static const text3Dark = Color(0xFFA6ADB8);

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
  static const upBorderLight = Color(0xFF666D78);
  static const upTextLight = Color(0xFF666D78);
  static const upBorderDark = Color(0xFF9A9DA2);
  static const upTextDark = Color(0xFF9A9DA2);
}

/// 三连图标的尺寸，详情页与全屏各一档，统一定义避免各写各的。
abstract final class AppTypographyIconSize {
  /// 详情页三连行图标（计数级，不抢标题视线）
  static const detailAction = 24.0;

  /// 详情页图标的方形占位
  static const detailBox = 24.0;
}

/// 以 4dp 为基线，固定留白不随系统字号放大。
abstract final class AppMetric {
  static const cardGap = 4.0;
  static const cardBorderWidth = 0.6;
  static const gridGap = cardGap;
  static const gridPadding = cardGap;
  static const feedRowGap = cardGap;
  static const homeColumnGap = cardGap;
  static const homeColumnGapCompact = cardGap;
  static const homeRowGap = cardGap;
  static const homeRowGapCompact = cardGap;
  static const homeCardTopGap = 7.0;
  static const homeCardTopGapCompact = 5.0;
  static const homeCardSidePad = 8.0;
  static const homeCardBottomPad = 4.0;
  static const homeAuthorMinHeight = 32.0;

  /// 卡片、封面、弹层：统一 12dp 圆角。
  static const cardRadius = 12.0;

  /// 输入框、按钮、标签：统一 10dp 圆角。
  static const controlRadius = 10.0;

  /// 弹窗与底部面板：统一 20dp 圆角。
  static const sheetRadius = 20.0;
  static const pillRadius = 999.0;
  static const coverAspect = 1.29;
  static const cardTextPadH = 8.0;
  static const cardTextPadV = 8.0;
  static const cardTitleGap = 8.0;
  static const cardTitleFontSize = 14.0;
  static const cardTitleHeight = 1.4;
  static const authorSize = 12.0;
  static const authorHeight = 1.35;

  static double cardTextExtent(double Function(double) scale) {
    final title = (scale(cardTitleFontSize) * cardTitleHeight).ceilToDouble();
    final author = (scale(authorSize) * authorHeight).ceilToDouble();
    return 2 * cardTextPadV +
        2 * title +
        cardTitleGap +
        author.clamp(18.0, double.infinity);
  }

  // ---------- 横卡封面（相关推荐 / 收藏 / 历史 等横向列表）----------
  /// 官方 resources.arsc：detail_recommend_cover_width = 128dip，
  /// detail_recommend_cover_height = 72dip。固定尺寸，不随比例变化。
  static const hCardCoverWidth = 128.0;
  static const hCardCoverHeight = 72.0;

  // ---------- UP 徽章尺寸 ----------
  /// 官方截图原生分辨率实测 54x46px / 4 = **13.5 x 11.5dp**，
  /// 圆角约 3dp、描边 1dp。灰色空心框 + 灰字，框内透明。
  static const upBadgeHeight = 14.0;
  static const upBadgeRadius = 3.0;
  static const upBadgeBorderWidth = 1.0;
  static const upBadgeFontSize = 9.0;
  static const upBadgePadH = 3.0;
  static const upBadgePadV = 0.0;

  /// 封面底部统计行（播放 / 弹幕 / 时长）字号
  static const coverStatFontSize = 11.0;

  /// 封面底部统计行距封面底边、左右边的内缩
  static const coverStatInset = 5.0;

  // ---------- 底部导航 ----------
  static const navBarHeight = 64.0;
  static const navIconSize = 24.0;
  static const navLabelSize = 12.0;
  static const quickActionSize = 44.0;

  // ---------- 顶部栏 ----------
  static const topBarHeight = 48.0;

  /// 顶栏头像直径
  static const topAvatarSize = 36.0;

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
