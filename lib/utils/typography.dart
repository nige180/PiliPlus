import 'package:material_ui/material_ui.dart';

/// 统一的排版体系（Typography System）
///
/// 设计原则：
/// 1. 字号阶梯（Type Scale）：以 4px 为基本步进的收敛阶梯，
///    去掉 10.5 / 12.5 / 13.5 这类半像素值，保证层级清晰。
/// 2. 行高（Line Height）：中文正文 1.45~1.5，标题 1.25~1.35，
///    中文方块字在 1.0 行高下会显得拥挤，统一收紧到规范区间。
/// 3. 字间距（Letter Spacing）：中文为等宽方块字，统一置 0，
///    避免 Material 默认的 0.25~0.5 在中文下形成松散断字。
/// 4. 字重（Font Weight）：正文 400，次级信息 400，标题 600，
///    按钮/标签 500，形成"粗细即层级"的视觉秩序。
abstract final class AppTypography {
  // ---------- 字号阶梯（对齐官方 B 站 9.23.0 视觉度量） ----------
  // 计数类（播放量 / 弹幕数 / 时长）：最低一层，永远不加粗
  static const double sizeCover = 10; // 封面角标、时长
  static const double sizeMicro = 11; // 三连行计数、卡片计数
  static const double sizeMeta = 12; // 元信息、日期、粉丝数
  static const double sizeCaption = 12; // 辅助说明、时间戳
  static const double sizeBodySmall = 13; // 次要正文
  static const double sizeBody = 14; // 正文
  static const double sizeName = 14; // UP 主名、列表主名
  static const double sizeBodyLarge = 15; // 大正文、输入框
  static const double sizeTitleSmall = 16; // 小标题 / 卡片标题
  static const double sizeTitle = 18; // AppBar 标题
  static const double sizeTitleLarge = 20; // 详情页标题 / 页面标题
  static const double sizeHeadline = 22; // 大标题
  static const double sizeDisplay = 24; // 展示型数字/标题

  // ---------- 行高倍数 ----------
  static const double heightBody = 1.5; // 长段落正文
  static const double heightBodyTight = 1.35; // 列表项正文
  static const double heightTitle = 1.3; // 标题
  static const double heightCaption = 1.35; // 辅助信息

  // ---------- 字间距 ----------
  static const double tracking = 0;

  /// 全局默认文本样式：用于兜住所有未显式声明行高的 Text
  static const TextStyle bodyDefault = TextStyle(
    fontSize: sizeBody,
    height: heightBodyTight,
    letterSpacing: tracking,
    fontWeight: FontWeight.w400,
  );

  /// 构建完整的 Material TextTheme
  ///
  /// [fontFamily] 用户自定义字体；[globalWeight] 用户在设置页选择的全局字重，
  /// 非 normal 时覆盖所有层级的字重（保留原有设置行为）。
  static TextTheme textTheme({
    required ColorScheme colorScheme,
    String? fontFamily,
    bool relaxedReading = false,
    FontWeight globalWeight = FontWeight.w400,
  }) {
    final lineHeight = relaxedReading ? 1.7 : heightBody;
    final onSurface = colorScheme.onSurface;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;
    final overrideWeight = globalWeight != FontWeight.w400;

    TextStyle s({
      required double size,
      required double height,
      FontWeight weight = FontWeight.w400,
      Color? color,
      double? letterSpacing,
    }) {
      return TextStyle(
        fontSize: size,
        height: height,
        letterSpacing: letterSpacing ?? tracking,
        fontWeight: overrideWeight ? globalWeight : weight,
        fontFamily: fontFamily,
        color: color ?? onSurface,
      );
    }

    return TextTheme(
      // 展示型：特大数字、空状态主标题
      displayLarge: s(size: 34, height: 1.2, weight: FontWeight.w600),
      displayMedium: s(size: 30, height: 1.2, weight: FontWeight.w600),
      displaySmall: s(size: sizeDisplay, height: 1.25, weight: FontWeight.w600),

      // 标题型：页面大标题
      headlineLarge: s(size: 24, height: heightTitle, weight: FontWeight.w600),
      headlineMedium: s(
        size: sizeHeadline,
        height: heightTitle,
        weight: FontWeight.w600,
      ),
      headlineSmall: s(
        size: sizeTitleLarge,
        height: heightTitle,
        weight: FontWeight.w600,
      ),

      // 区块标题 / 列表主标题
      titleLarge: s(
        size: sizeTitleLarge,
        height: heightTitle,
        weight: FontWeight.w600,
      ),
      titleMedium: s(
        size: 16,
        height: heightBodyTight,
        weight: FontWeight.w500,
      ),
      titleSmall: s(size: 15, height: heightBodyTight, weight: FontWeight.w500),

      // 正文
      bodyLarge: s(size: sizeBodyLarge, height: lineHeight),
      bodyMedium: s(size: sizeBody, height: lineHeight),
      bodySmall: s(size: sizeBodySmall, height: heightBodyTight),

      // 标签 / 按钮 / 辅助信息
      labelLarge: s(size: 14, height: heightBodyTight, weight: FontWeight.w500),
      labelMedium: s(
        size: sizeCaption,
        height: heightCaption,
        weight: FontWeight.w500,
        color: onSurfaceVariant,
      ),
      labelSmall: s(
        size: sizeMicro,
        height: heightCaption,
        color: onSurfaceVariant,
      ),
    );
  }

  /// 半像素字号归一到阶梯上，供迁移旧代码时使用
  static double snap(double raw) {
    const ladder = <double>[10, 11, 12, 13, 14, 15, 16, 17, 18, 20, 22, 24, 26];
    var best = ladder.first;
    var min = (raw - best).abs();
    for (final step in ladder.skip(1)) {
      final d = (raw - step).abs();
      if (d < min) {
        min = d;
        best = step;
      }
    }
    return best;
  }
}
