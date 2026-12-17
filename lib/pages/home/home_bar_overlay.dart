import 'package:material_ui/material_ui.dart';

/// 首页悬浮顶栏模式下，告诉各个频道页需要在滚动内容顶部预留的顶栏高度。
///
/// 顶栏与频道 Tab 改为纯绘制层位移（不改变 Column 高度），因此滚动时
/// 不会每一帧重新布局整个 TabBarView / 列表，首页滑动更跟手。
class HomeBarOverlayScope extends InheritedWidget {
  const HomeBarOverlayScope({
    super.key,
    required this.topInset,
    required super.child,
  });

  /// 需要加到滚动内容最顶部的内边距（仅在悬浮模式 > 0）。
  final double topInset;

  static double topInsetOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<HomeBarOverlayScope>()
            ?.topInset ??
        0.0;
  }

  @override
  bool updateShouldNotify(covariant HomeBarOverlayScope oldWidget) =>
      oldWidget.topInset != topInset;
}
