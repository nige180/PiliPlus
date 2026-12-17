import 'package:material_ui/material_ui.dart' show Color, Offset, Shadow;

/// 全 App 统一的设计令牌。
///
/// 所有颜色与尺寸只在这里定义，调用点一律引用这里的常量，
/// 避免出现「同一个图标在不同页面大小不一」「改了一处漏了另一处」的问题。
///
/// 数值来源：bilibili 9.23.0 官方安装包 resources.arsc 的 Ga* 中性色阶，
/// 以及官方首页 / 全屏播放截图的实际测量值。
abstract final class AppPalette {
  // ---------- 品牌色（B 站官方 #FB7299）与点缀色 ----------
  static const brandLight = Color(0xFFFB7299);
  static const brandDark = Color(0xFFFF85AD);

  /// 与品牌粉呼应的官方蓝：用于话题、链接与信息强调。
  static const accentLight = Color(0xFF00AEEC);
  static const accentDark = Color(0xFF4FC3F7);

  static const linkLight = Color(0xFF00AEEC);
  static const linkDark = Color(0xFF4FC3F7);

  // ---------- 页面 / 卡片 / 导航 三层（B 站官方 Ga 色阶）----------
  /// 列表/频道页底色：官方 Ga1 #F1F2F3，让白色卡片有明确边界，
  /// 不再出现「白卡片铺在白页面上的平铺感」。
  static const pageLight = Color(0xFFF1F2F3);

  /// 夜间页面底色：中性近黑，比卡片更深一阶。
  static const pageDark = Color(0xFF0E0F11);

  /// 卡片、导航栏、浮层底色：官方 Ga0 纯白（夜间抬升一阶）。
  static const cardLight = Color(0xFFFFFFFF);
  static const cardDark = Color(0xFF1A1B1E);

  // ---------- 中间容器层级（输入条、标签底板、浮层）----------
  static const containerLight = Color(0xFFF6F7F8);
  static const containerDark = Color(0xFF222326);
  static const highestLight = Color(0xFFF4F5F7);
  static const highestDark = Color(0xFF2A2C30);

  // ---------- 文字（官方 Ga 中性阶）----------
  /// 一级：标题、正文
  static const text1Light = Color(0xFF18191C);
  static const text1Dark = Color(0xFFE7E9EB);

  /// 二级：UP 主名、辅助信息
  static const text2Light = Color(0xFF61666D);
  static const text2Dark = Color(0xFFA2A7AE);

  /// 三级：播放量、弹幕数、时长等计数（对最高层表面仍保持 4.5:1）
  static const text3Light = Color(0xFF696F79);
  static const text3Dark = Color(0xFFA6ADB8);

  /// 弱化提示/占位（官方 Ga4，仅用于非正文信息）
  static const text4Light = Color(0xFF9499A0);
  static const text4Dark = Color(0xFF777C85);

  /// 分割线 / 描边：官方 Ga2 细线，不使用冷蓝色。
  static const lineLight = Color(0xFFE3E5E7);
  static const lineDark = Color(0xFF303134);

  /// 嵌套区块（评论回复、引用动态、转发卡片）的中性浅底
  static const nestedLight = Color(0xFFF6F7F8);
  static const nestedDark = Color(0xFF232428);

  /// 输入条 / 搜索框 / 标签底板
  static const fieldLight = Color(0xFFF1F2F3);
  static const fieldDark = Color(0xFF242529);

  /// 骨架屏 / 占位块
  static const skeletonLight = Color(0xFFE9EBED);
  static const skeletonDark = Color(0xFF2B2D31);

  /// 封面上的半透明黑底（时长、播放量的压暗衬底）
  static const coverScrim = Color(0x99000000);

  // ---------- UP 徽章 ----------
  /// 官方截图超放大取样：灰色圆角空心框 + 灰字，框内透明。
  /// 描边/字色与次级文字同阶，不是粉色。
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

  /// 页面/卡片统一间距刻度，避免各页面各写一套魔法数字。
  static const pagePadding = 16.0;
  static const pagePaddingCompact = 12.0;
  static const cardInnerPad = 12.0;
  static const sectionGap = 12.0;
  static const hairlineRadius = 2.0;
  static const thumbRadius = 4.0;
  static const miniRadius = 5.0;
  static const tagRadius = 6.0;
  static const chipRadius = 8.0;
  static const bubbleRadius = 14.0;
  static const touchTarget = 44.0;
  static const touchTargetLarge = 48.0;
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

  /// 卡片、封面：统一 12dp 圆角（B 站官方卡片半径）。
  static const cardRadius = 12.0;

  /// 输入框、按钮、图标底板：统一 10dp 圆角。
  static const controlRadius = 10.0;

  /// 分组面板、设置页大卡片：12dp 圆角。
  static const sectionRadius = 12.0;

  /// 弹窗与底部面板：统一 16dp 圆角。
  static const sheetRadius = 16.0;

  /// 胶囊形控件（搜索栏、标签页、提示条）的统一圆角。
  static const pillRadius = 999.0;

  // ---------- 动态列表卡片（B 站动态样式）----------
  static const dynamicMarginH = 8.0;
  static const dynamicGap = 8.0;
  static const dynamicRadius = 12.0;
  static const dynamicPadH = 14.0;
  static const dynamicAvatarSize = 42.0;
  static const dynamicActionHeight = 44.0;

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
  static const navBarHeight = 54.0;

  /// 底部导航：对齐 B 站官方通栏白底 + 顶部细分割线，
  /// 不再使用悬浮圆角胶囊。
  static const dockRadius = 0.0;
  static const dockMarginH = 0.0;
  static const dockMarginBottom = 0.0;
  static const dockMaxWidth = 720.0;
  static const dockDividerHeight = 0.5;
  static const dockTopPad = 5.0;
  static const navItemHeight = 46.0;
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

/// 统一的字号刻度，供页面逐步替代散落的 `fontSize: 13.5` 等魔法数字。
abstract final class AppTextSize {
  static const double micro = 9.0;
  static const double labelTiny = 10.0;
  static const double caption = 11.0;
  static const double captionWide = 11.5;
  static const double label = 12.0;
  static const double bodySmall = 13.0;
  static const double bodyTight = 13.5;
  static const double body = 14.0;
  static const double bodyWide = 14.5;
  static const double bodyLarge = 15.0;
  static const double title = 16.0;
  static const double titleLarge = 17.0;
  static const double headline = 18.0;
  static const double display = 20.0;
  static const double displayLarge = 24.0;
  static const double hero = 26.0;
}

/// 播放器、直播、截图等叠在视频画面上的浮层配色。
/// 这些颜色不能跟随浅色/深色页面主题反色，否则会失去对视频画面的对比度；
/// 统一收口在这里，避免各文件各写一套 `Colors.white.withValues(...)`。
abstract final class AppOverlayPalette {
  static const white = Color(0xFFFFFFFF);
  static const white90 = Color(0xE6FFFFFF);
  static const white70 = Color(0xB3FFFFFF);
  static const white54 = Color(0x8AFFFFFF);
  static const white38 = Color(0x61FFFFFF);
  static const white24 = Color(0x3DFFFFFF);
  static const white12 = Color(0x1FFFFFFF);
  static const black = Color(0xFF000000);
  static const black54 = Color(0x8A000000);
  static const black45 = Color(0x73000000);
  static const black38 = Color(0x61000000);
  static const black26 = Color(0x42000000);
  static const black12 = Color(0x1F000000);
  static const scrimSoft = Color(0x66000000);
  static const scrim = Color(0x99000000);
  static const scrimStrong = Color(0xCC000000);
  static const disabled = Color(0x66FFFFFF);

  /// 浮层按钮的按下态 / 选中态背景
  static const pressed = Color(0x33FFFFFF);
  static const selected = Color(0x4DFFFFFF);

  /// 浮层上的文字阴影，保证亮色画面上可读。
  static const textShadows = <Shadow>[
    Shadow(color: Color(0x99000000), blurRadius: 4, offset: Offset(0, 1)),
  ];
}

/// 统一的动效时长，避免各页面分别写 120/150/200/250ms。
abstract final class AppMotion {
  static const fast = Duration(milliseconds: 120);
  static const normal = Duration(milliseconds: 200);
  static const slow = Duration(milliseconds: 280);
}
