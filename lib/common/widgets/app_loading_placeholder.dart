import 'package:PiliPlus/common/assets.dart';
import 'package:material_ui/material_ui.dart';

/// 全站统一的加载占位图，避免各页面重复拼装 Image.asset 与缓存参数。
class AppLoadingPlaceholder extends StatelessWidget {
  const AppLoadingPlaceholder({
    super.key,
    this.width,
    this.height,
    this.cacheWidth,
  });

  final double? width;
  final double? height;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      Assets.loading,
      width: width,
      height: height,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      filterQuality: FilterQuality.low,
    );
  }
}
