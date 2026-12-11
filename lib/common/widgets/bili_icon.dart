import 'package:material_ui/material_ui.dart';

/// 官方客户端图标（从 B 站 8.x APK 的 `biliplayer_ic_topbar_*` 抽取）。
///
/// 这些位图是白色单通道（LA/P 模式），本身不带颜色，
/// 因此必须用 [colorBlendMode] = srcIn 上色，否则在浅色背景上不可见。
/// 尺寸按 24dp 设计稿使用；资源是 3x（66px），2x/1x 屏由 Flutter 缩放。
enum BiliIcon {
  back('back'),
  coin('coin_bold'),
  coined('coined_bold'),
  favorite('favorite_bold'),
  favorited('favorited_bold'),
  like('like_bold'),
  liked('liked_bold'),
  dislike('dislike_bold'),
  disliked('disliked_bold'),
  share('share_bold'),
  overflow('overflow_bold'),
  replay('replay_bold'),
  charge('charge_bold'),
  floatWindow('floatwindow_bold'),
  listen('listen_bold'),
  tv('tv_gray'),
  backArrow('back_arrow'),
  home('home'),
  danmakuOn('danmaku_on'),
  danmakuOff('danmaku_off'),
  danmakuSetting('danmaku_setting'),
  danmakuBig('danmaku_big'),
  danmakuSmall('danmaku_small'),
  danmakuCount('danmaku_count'),
  playCount('play_count'),
  lock('lock'),
  pip('pip'),
  miniplayer('miniplayer'),
  flip('flip'),
  subtitle('subtitle'),
  quality('quality'),
  speed('speed'),
  fullscreen('fullscreen'),
  comment('comment');

  const BiliIcon(this.file);

  final String file;

  String get asset => 'assets/bili_icons/$file.png';
}

/// 官方图标组件：默认 20dp，跟随主题色上色。
class BiliIconWidget extends StatelessWidget {
  const BiliIconWidget(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.opacity,
  });

  final BiliIcon icon;
  final double? size;
  final Color? color;
  final double? opacity;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? Theme.of(context).colorScheme.onSurface;
    // 未显式指定时跟随 IconTheme，避免同一排里 20 / 22 / 24 混着
    final side = size ?? IconTheme.of(context).size ?? 22;
    final img = Image.asset(
      icon.asset,
      width: side,
      height: side,
      color: tint,
      colorBlendMode: BlendMode.srcIn,
      filterQuality: FilterQuality.medium,
      isAntiAlias: true,
    );
    return opacity == null ? img : Opacity(opacity: opacity!, child: img);
  }
}
