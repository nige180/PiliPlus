import 'package:material_ui/material_ui.dart';

/// 排版令牌（Type Scale）与间距栅格（4pt Grid）。
///
/// 目的：把原先散落在 700+ 处的硬编码 fontSize（12/13/14 互相抢层级、
/// 9/10px 角标低于可读下限、多数 TextStyle 无行高）收敛为 8 个语义字号，
/// 并统一到 4 的倍数间距。
///
/// 使用约定：
/// - 标题类用 [display] / [headline] / [title]，正文用 [body] / [bodyLong]，
///   辅助信息用 [caption]，角标用 [micro]（11px 是阅读下限）。
/// - 纯装饰的微型字（等级徽章、楼层号）走 [badge]（10px），不参与正文阶梯。
/// - 中文行高 1.4~1.6；大字号可用负字距（−0.1 ~ −0.2），正文保持 0。
/// - 间距只从 [AppSpace] 取值，不再出现 5 / 6 / 9 / 10 这类散值。
abstract final class AppTypography {
  const AppTypography._();

  // ---------- 字号阶梯 ----------

  /// 20 / 26 · 600 —— 页面大标题
  static const display = TextStyle(
    fontSize: 20,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );

  /// 17 / 24 · 600 —— 视频标题
  static const headline = TextStyle(
    fontSize: 17,
    height: 1.41,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
  );

  /// 15 / 22 · 500 —— 卡片标题、区块标题
  static const title = TextStyle(
    fontSize: 15,
    height: 1.47,
    fontWeight: FontWeight.w500,
  );

  /// 13 / 19 · 500 —— 双列卡片标题。
  ///
  /// 首页是 240dp 上限的栅格，390dp 屏算出两列、卡宽约 173dp，
  /// 一行只放得下约 11 个汉字；15px 在这里放不下两行，必须降一档。
  static const titleCompact = TextStyle(
    fontSize: 13,
    height: 1.46,
    fontWeight: FontWeight.w500,
  );

  /// 11 / 15 · 400 —— 双列卡片的元信息（UP 主、播放量）
  static const metaCompact = TextStyle(fontSize: 11, height: 1.36);

  /// 14 / 21 · 400 —— 正文（短）
  static const body = TextStyle(fontSize: 14, height: 1.5);

  /// 14 / 22.4 · 400 —— 正文（长段落：简介、专栏）
  static const bodyLong = TextStyle(fontSize: 14, height: 1.6);

  /// 13 / 19 · 400 —— 次级信息：UP 主名、功能按钮、弹幕设置
  static const label = TextStyle(fontSize: 13, height: 1.46);

  /// 12 / 17 · 400 —— 辅助信息：播放量、弹幕数、时间
  static const caption = TextStyle(fontSize: 12, height: 1.42);

  /// 11px —— 最小可读字号（供 PBadge 等只接受 double 的组件使用）
  static const double microSize = 11;

  /// 11 / 14 · 500 —— 角标：时长、集数、直播中（最小可读字号）
  static const micro = TextStyle(
    fontSize: 11,
    height: 1.27,
    fontWeight: FontWeight.w500,
  );

  /// 10px —— 纯装饰微型字：等级徽章、楼层号、角标上的计数。
  /// 不承担阅读，允许低于 11px 正文下限。
  static const double badgeSize = 10;
  static const badge = TextStyle(
    fontSize: badgeSize,
    height: 1.3,
    fontWeight: FontWeight.w500,
  );

  /// 数字等宽，避免播放量跳动时抖动
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  /// 映射到 Material 3 的 TextTheme 角色。
  ///
  /// [fontWeight] 只在用户显式设置了全局字重偏好时传入，
  /// 未设置时保留每个角色自己的字重。
  static TextTheme textTheme({FontWeight? fontWeight}) {
    TextStyle w(TextStyle style) =>
        fontWeight == null ? style : style.copyWith(fontWeight: fontWeight);

    return TextTheme(
      displayLarge: w(display),
      displayMedium: w(display),
      displaySmall: w(display),
      headlineLarge: w(headline),
      headlineMedium: w(headline),
      headlineSmall: w(headline),
      titleLarge: w(title),
      titleMedium: w(title),
      titleSmall: w(label),
      bodyLarge: w(body),
      bodyMedium: w(body),
      bodySmall: w(caption),
      labelLarge: w(title),
      labelMedium: w(caption),
      labelSmall: w(micro),
    );
  }
}

/// 4pt 间距栅格。所有 padding / margin / SizedBox 从这里取值。
abstract final class AppSpace {
  const AppSpace._();

  static const double hairline = 2;
  static const double xxs = 4;

  /// 标题与元信息之间
  static const double xs = 8;

  /// 卡片内边距、卡片间距
  static const double s = 12;

  /// 页面左右边距、内容分组
  static const double m = 16;

  /// 区块之间
  static const double l = 24;

  /// 页面大分段
  static const double xl = 32;

  static const EdgeInsets page = EdgeInsets.symmetric(horizontal: m);
  static const EdgeInsets card = EdgeInsets.all(s);

  /// 卡片封面下方的文字区：左右轻微内缩，上下用 10/12 保持呼吸
  static const EdgeInsets cardText = EdgeInsets.fromLTRB(2, 10, 2, 12);
}
