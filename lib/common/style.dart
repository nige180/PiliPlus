import 'package:PiliPlus/common/design_tokens.dart';
import 'package:material_ui/material_ui.dart'
    show
        Border,
        BorderRadius,
        BorderSide,
        BoxConstraints,
        Brightness,
        BoxDecoration,
        ButtonStyle,
        Color,
        ColorScheme,
        EdgeInsets,
        FontWeight,
        Radius,
        RoundedRectangleBorder,
        TextStyle,
        ThemeData,
        VisualDensity;

abstract final class Style {
  /// 列表卡片的通用间距，对齐官方首页双列
  static const cardSpace = AppMetric.gridGap;

  /// 首页双列视频流间距（与 cardSpace 一致）
  static const homeGridSpace = AppMetric.gridGap;

  /// 网格外侧页边距
  static const homeGridPadding = AppMetric.gridPadding;
  static const safeSpace = 12.0;

  /// 输入框、按钮、菜单等控件的统一圆角（12dp）
  static const mdRadius = BorderRadius.all(
    Radius.circular(AppMetric.controlRadius),
  );

  /// 图片/封面统一圆角（16dp）
  static const imgRadius = Radius.circular(AppMetric.cardRadius);
  static const borderRadius6 = BorderRadius.all(.circular(6));

  /// 卡片统一圆角（16dp）
  static const cardRadius = BorderRadius.all(.circular(AppMetric.cardRadius));

  /// 设置分组、个人页头卡等大面板圆角（20dp）
  static const sectionRadius = BorderRadius.all(
    Radius.circular(AppMetric.sectionRadius),
  );

  /// 输入栏与搜索框圆角（14dp）
  static const fieldRadius = BorderRadius.all(.circular(14));

  /// 实心 / 描边按钮圆角（14dp）
  static const buttonRadius = BorderRadius.all(.circular(14));

  /// 胶囊形控件（标签页、搜索条、提示）
  static const pillRadius = BorderRadius.all(
    Radius.circular(AppMetric.pillRadius),
  );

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
  static const dialogRadius = BorderRadius.all(
    Radius.circular(AppMetric.sheetRadius),
  );
  static const sheetRadius = BorderRadius.all(
    Radius.circular(AppMetric.sheetRadius),
  );
  static const dockRadius = BorderRadius.all(
    Radius.circular(AppMetric.dockRadius),
  );
  static const dialogFixedConstraints = BoxConstraints.tightFor(width: 420);

  /// 顶栏高度：引用统一令牌，避免两处各写一个值
  static const topBarHeight = AppMetric.topBarHeight;
  static const buttonStyle = ButtonStyle(
    visualDensity: VisualDensity(horizontal: -2, vertical: -1.25),
    tapTargetSize: .shrinkWrap,
  );
  static const placeHolder = '\uFFFC';

  /// All list cards use the same text inset as the home feed.
  static const cardContentPadding = EdgeInsets.fromLTRB(
    AppMetric.homeCardSidePad,
    AppMetric.homeCardTopGap,
    AppMetric.homeCardSidePad,
    AppMetric.homeCardBottomPad,
  );
  static const cardContentPaddingCompact = EdgeInsets.fromLTRB(
    AppMetric.homeCardSidePad,
    AppMetric.homeCardTopGapCompact,
    AppMetric.homeCardSidePad,
    AppMetric.homeCardBottomPad,
  );
  static const cardTitleStyle = TextStyle(
    fontSize: AppMetric.cardTitleFontSize,
    fontWeight: FontWeight.w600,
    height: AppMetric.cardTitleHeight,
    letterSpacing: 0,
  );
  static const cardMetaStyle = TextStyle(
    fontSize: AppMetric.authorSize,
    height: AppMetric.authorHeight,
    letterSpacing: 0,
  );

  /// Card surface color shared by explicit Material cards. In pure-black mode
  /// the surface is true black while cards stay one elevated step above it.
  static Color cardColor(ThemeData theme) =>
      theme.cardTheme.color ?? theme.colorScheme.surface;

  /// 内容详情页（视频详情、评论、文章、动态详情）的正文底色：
  /// 浅色纯白、夜间卡片墨色，始终比列表页(Ga1)亮一阶。
  static Color contentColor(ThemeData theme) => theme.colorScheme.surface;

  /// 列表页底色（Ga1）：白卡片浮在浅灰底上，形成 B 站式层次。
  static Color pageColor(ThemeData theme) => theme.scaffoldBackgroundColor;

  /// 卡片描边：浅色模式降低对比，主要靠灰底衬托白色卡片；
  /// 夜间保留清晰描边。
  static Color cardBorderColor(ColorScheme colorScheme) =>
      colorScheme.brightness == Brightness.light
      ? colorScheme.outlineVariant.withValues(alpha: .55)
      : colorScheme.outlineVariant;

  /// Every card uses the same thin outline in light and dark themes.
  static RoundedRectangleBorder cardShape(
    ColorScheme colorScheme, {
    BorderRadius radius = cardRadius,
  }) => RoundedRectangleBorder(
    borderRadius: radius,
    side: BorderSide(
      color: cardBorderColor(colorScheme),
      width: AppMetric.cardBorderWidth,
    ),
  );

  /// 卡片底 + 圆角 + 细描边的统一装饰，供不能裁剪的滚动卡片使用。
  static BoxDecoration cardDecoration(
    ColorScheme colorScheme, {
    BorderRadius radius = cardRadius,
    Color? color,
  }) => BoxDecoration(
    color: color ?? colorScheme.surface,
    borderRadius: radius,
    border: Border.all(
      color: cardBorderColor(colorScheme),
      width: AppMetric.cardBorderWidth,
    ),
  );
}
