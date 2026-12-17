import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/widgets/app_empty_state.dart';
import 'package:material_ui/material_ui.dart';

import 'package:PiliPlus/common/design_tokens.dart';

class HttpError extends StatelessWidget {
  const HttpError({
    super.key,
    this.isSliver = true,
    this.errMsg,
    this.onReload,
    this.btnText,
    this.safeArea = true,
    this.icon = AppIcons.cloudOff,
    this.description,
  });

  final bool isSliver;
  final String? errMsg;
  final VoidCallback? onReload;
  final String? btnText;
  final bool safeArea;
  final IconData icon;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    final child = Column(
      mainAxisSize: .min,
      mainAxisAlignment: .center,
      crossAxisAlignment: .center,
      children: [
        AppEmptyState(
          message: errMsg,
          description: description,
          icon: icon,
          onAction: onReload,
          actionLabel: btnText,
        ),
        if (safeArea) SizedBox(height: 40 + bottom),
      ],
    );

    return isSliver
        ? SliverToBoxAdapter(child: child)
        : SizedBox(width: double.infinity, child: child);
  }
}
