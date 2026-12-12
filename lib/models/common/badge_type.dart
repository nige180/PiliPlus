// ignore_for_file: constant_identifier_names

enum PBadgeType {
  primary,
  secondary,
  gray,
  error,
  line_primary,
  line_secondary,
  free,
  shop,

  /// 首页卡片作者名左侧的「UP」标：粉色空心描边 + 粉字，框内透明
  /// 全站 UP 徽章统一走这一个类型，颜色/描边由 design_tokens 统一调度
  up,
}

enum PBadgeSize { medium, small }
