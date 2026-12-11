import 'package:PiliPlus/models/common/stat_type.dart';
import 'package:PiliPlus/utils/num_utils.dart';
import 'package:material_ui/material_ui.dart';

class StatWidget extends StatelessWidget {
  final StatType type;
  final dynamic value;
  final Color? color;
  final double iconSize;
  final double? fontSize;

  const StatWidget({
    super.key,
    required this.type,
    required this.value,
    this.color,
    this.iconSize = 10.5,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    // 计数属于三级信息：浅灰、11px、不加粗
    Color color =
        this.color ??
        Theme.of(context).colorScheme.outline.withValues(alpha: 0.66);
    return Row(
      spacing: 2,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          type.iconData,
          semanticLabel: type.label,
          size: iconSize,
          color: color,
        ),
        Text(
          NumUtils.numFormat(value),
          style: TextStyle(fontSize: fontSize ?? 11, color: color, height: 1.3),
        ),
      ],
    );
  }
}
