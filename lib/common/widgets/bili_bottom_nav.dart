import 'package:PiliPlus/common/style.dart';
import 'package:material_ui/material_ui.dart';

/// 底部导航栏条目
class BiliBottomNavItem {
  const BiliBottomNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final Widget icon;
  final Widget selectedIcon;
}

/// 与 B 站官方一致的底部导航栏。
///
/// 官方尺寸（`dimen/bottom_navigation_height` 48dp、
/// `homepage_bottom_navigation_garb_height` 52dp、
/// `design_bottom_navigation_icon_size` 24dp）：整条通栏、无悬浮胶囊、
/// 顶部一条 0.5dp 发丝线、图标 24、文字 10.5。
/// 常驻显示，不参与滚动隐藏。
class BiliBottomNav extends StatelessWidget {
  const BiliBottomNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onTap,
  });

  final List<BiliBottomNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  /// 通栏高度（不含底部安全区）
  static const double height = 52;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final selectedColor = colorScheme.primary;
    final unselectedColor = colorScheme.onSurfaceVariant;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? colorScheme.surface
            : Style.cardSurface,
        border: Border(
          top: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              for (int i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    child: _NavItem(
                      item: items[i],
                      selected: i == selectedIndex,
                      selectedColor: selectedColor,
                      unselectedColor: unselectedColor,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.selected,
    required this.selectedColor,
    required this.unselectedColor,
  });

  final BiliBottomNavItem item;
  final bool selected;
  final Color selectedColor;
  final Color unselectedColor;

  @override
  Widget build(BuildContext context) {
    final color = selected ? selectedColor : unselectedColor;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconTheme(
          data: IconThemeData(size: 24, color: color),
          child: selected ? item.selectedIcon : item.icon,
        ),
        const SizedBox(height: 2),
        Text(
          item.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10.5,
            height: 1.2,
            color: color,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
