import 'package:PiliPlus/models/common/stat_type.dart';
import 'package:PiliPlus/utils/num_utils.dart';
import 'package:PiliPlus/common/widgets/bili_official_icon.dart';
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
    this.iconSize = 13,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    // 计数属于三级信息：浅灰、11px、不加粗
    Color color =
        this.color ??
        Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      spacing: 3,
      mainAxisSize: MainAxisSize.min,
      children: [
        BiliOfficialIcon(
          type.iconData,
          semanticLabel: type.label,
          size: iconSize,
          color: color,
        ),
        Text(
          NumUtils.numFormat(value),
          maxLines: 1,
          style: TextStyle(fontSize: fontSize ?? 11, color: color, height: 1.25),
        ),
      ],
    );
  }
}
