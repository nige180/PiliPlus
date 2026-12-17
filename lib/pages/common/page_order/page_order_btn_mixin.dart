import 'package:PiliPlus/pages/common/page_order/page_order_mixin.dart';
import 'package:PiliPlus/common/app_icons.dart';
import 'package:material_ui/material_ui.dart';

mixin PageOrderBtnMixin<S extends StatefulWidget, R, T> on State<S> {
  PageOrderMixin<R, T> get controller;

  Widget get pageOrderBtn => Builder(
    builder: (context) => PopupMenuButton<bool>(
      icon: controller.pageDesc
          ? const Icon(AppIcons.sortNumericDescending)
          : const Icon(AppIcons.sortNumericAscending),
      initialValue: controller.pageDesc,
      tooltip: '页码顺序',
      onSelected: (value) {
        controller.updatePageOrder(value);
        (context as Element).markNeedsBuild();
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: false, child: Text('正序')),
        PopupMenuItem(value: true, child: Text('倒序')),
      ],
    ),
  );
}
