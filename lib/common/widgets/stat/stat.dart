import 'package:PiliPlus/common/typography.dart';
import 'package:PiliPlus/common/widgets/bili_icon.dart';
import 'package:PiliPlus/models/common/stat_type.dart';
import 'package:PiliPlus/utils/num_utils.dart';
import 'package:material_ui/material_ui.dart';

class StatWidget extends StatelessWidget {
  final StatType type;
  final dynamic value;
  final Color? color;
  final double iconSize;

  const StatWidget({
    super.key,
    required this.type,
    required this.value,
    this.color,
    this.iconSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    Color color =
        this.color ??
        Theme.of(context).colorScheme.outline.withValues(alpha: 0.8);
    return Row(
      spacing: 2,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (type.biliIcon case final icon?)
          BiliIconWidget(icon, size: iconSize, color: color)
        else
          Icon(
            type.iconData,
            semanticLabel: type.label,
            size: iconSize,
            color: color,
          ),
        Text(
          NumUtils.numFormat(value),
          style: AppTypography.caption.copyWith(color: color),
        ),
      ],
    );
  }
}
