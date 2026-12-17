import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/widgets/selection_text.dart';
import 'package:material_ui/material_ui.dart';

/// 全站统一空状态：圆角图标容器 + 标题 + 可选说明 + 可选主操作。
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    this.message,
    this.description,
    this.icon = AppIcons.inbox,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final String? message;
  final String? description;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: compact ? 20 : 40),
        Container(
          width: compact ? 56 : 72,
          height: compact ? 56 : 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            shape: BoxShape.circle,
            border: Border.all(color: scheme.outlineVariant, width: 0.6),
          ),
          child: Icon(
            icon,
            size: compact ? 28 : 36,
            color: scheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: compact ? 14 : 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
          child: SelectionText(
            message ?? '没有数据',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall,
          ),
        ),
        if (description?.isNotEmpty == true)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 4),
            child: Text(
              description!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppTextSize.bodySmall,
                color: scheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ),
        if (onAction != null) ...[
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: onAction,
            icon: const Icon(AppIcons.refresh, size: 18),
            label: Text(actionLabel ?? '点击重试'),
          ),
        ],
        SizedBox(height: compact ? 20 : 40),
      ],
    );
  }
}
