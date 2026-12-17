import 'package:PiliPlus/common/app_icons.dart';
import 'package:material_ui/material_ui.dart';

/// 弹幕/字幕设置面板共用的滑杆行，统一标签、重置按钮、间距与可点击尺寸。
class VideoSettingSlider extends StatelessWidget {
  const VideoSettingSlider({
    super.key,
    required this.label,
    required this.resetLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
    required this.onReset,
    this.valueLabel,
    this.sliderPadding = const EdgeInsets.symmetric(vertical: 16),
  });

  final String label;
  final String resetLabel;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;
  final VoidCallback onReset;
  final String? valueLabel;
  final EdgeInsetsGeometry sliderPadding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            IconButton(
              tooltip: '默认值: $resetLabel',
              onPressed: onReset,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              iconSize: 22,
              icon: Icon(
                AppIcons.refresh,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        Padding(
          padding: sliderPadding,
          child: Slider(
            min: min,
            max: max,
            value: value.clamp(min, max),
            divisions: divisions,
            label: valueLabel,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
