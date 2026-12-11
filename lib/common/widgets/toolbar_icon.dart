import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// 官方 B 站三连 / 工具栏图标。
///
/// 矢量路径取自 bilibili 官方网页播放页（www.bilibili.com），
/// 与官方 App 的图标语言一致：实心填充 + 路径内部负形镂空。
/// 原 FontAwesome 的 `FontAwesomeIcons.b`（字母 B）等图标已由此替代。
enum ToolbarIconType {
  like('assets/icons_toolbar/ic_toolbar_like.svg'),
  coin('assets/icons_toolbar/ic_toolbar_coin.svg'),
  fav('assets/icons_toolbar/ic_toolbar_fav.svg'),
  share('assets/icons_toolbar/ic_toolbar_share.svg'),
  more('assets/icons_toolbar/ic_toolbar_more.svg');

  const ToolbarIconType(this.asset);
  final String asset;
}

class ToolbarIcon extends StatelessWidget {
  const ToolbarIcon(
    this.type, {
    super.key,
    this.size = 20,
    this.color,
    this.semanticLabel,
  });

  final ToolbarIconType type;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final resolved =
        color ?? IconTheme.of(context).color ?? ColorScheme.of(context).outline;
    return Semantics(
      label: semanticLabel,
      child: SvgPicture.asset(
        type.asset,
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(resolved, BlendMode.srcIn),
      ),
    );
  }
}
