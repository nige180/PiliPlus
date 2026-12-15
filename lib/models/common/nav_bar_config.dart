import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/models/common/enum_with_label.dart';
import 'package:PiliPlus/pages/dynamics/view.dart';
import 'package:PiliPlus/pages/home/view.dart';
import 'package:PiliPlus/pages/mine/view.dart';
import 'package:material_ui/material_ui.dart';

enum NavigationBarType implements EnumWithLabel {
  home('首页', Icon(AppIcons.home), Icon(AppIcons.homeActive), HomePage()),
  dynamics(
    '动态',
    Icon(AppIcons.dynamics),
    Icon(AppIcons.dynamicsActive),
    DynamicsPage(),
  ),
  mine('我的', Icon(AppIcons.mine), Icon(AppIcons.mineActive), MinePage());

  @override
  final String label;
  final Icon icon;
  final Icon selectIcon;
  final Widget page;

  const NavigationBarType(this.label, this.icon, this.selectIcon, this.page);
}
