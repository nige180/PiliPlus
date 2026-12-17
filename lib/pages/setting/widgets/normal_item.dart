import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/widgets/flutter/list_tile.dart';
import 'package:PiliPlus/pages/setting/widgets/setting_style.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

class NormalItem extends StatefulWidget {
  final String? title;
  final ValueGetter<String>? getTitle;
  final String? subtitle;
  final ValueGetter<String>? getSubtitle;
  final Widget? leading;
  final Widget Function(ThemeData theme)? getTrailing;
  final void Function(BuildContext context, VoidCallback setState)? onTap;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? titleStyle;

  const NormalItem({
    this.title,
    this.getTitle,
    this.subtitle,
    this.getSubtitle,
    this.leading,
    this.getTrailing,
    this.onTap,
    this.contentPadding,
    this.titleStyle,
    super.key,
  }) : assert(title != null || getTitle != null);

  @override
  State<NormalItem> createState() => _NormalItemState();
}

class _NormalItemState extends State<NormalItem> {
  @override
  Widget build(BuildContext context) {
    late final theme = Theme.of(context);
    Widget? subtitle;
    if ((widget.subtitle ?? widget.getSubtitle?.call()) case final text?) {
      subtitle = Text(
        text,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: SettingStyle.subtitle(theme),
      );
    }
    return ListTile(
      contentPadding: widget.contentPadding ?? SettingStyle.rowPadding,
      minVerticalPadding: 8,
      titleAlignment: ListTileTitleAlignment.center,
      onTap: widget.onTap == null
          ? null
          : () => widget.onTap!(context, refresh),
      title: Text(
        widget.title ?? widget.getTitle!(),
        style: widget.titleStyle ?? SettingStyle.title(theme),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: subtitle,
      leading: widget.leading == null
          ? null
          : SettingStyle.iconTile(theme, widget.leading!),
      trailing: widget.getTrailing != null
          ? SettingStyle.trailing(theme, widget.getTrailing!(theme))
          : widget.onTap != null
          ? Icon(
              AppIcons.chevron,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            )
          : null,
    );
  }

  void refresh() {
    if (mounted) {
      setState(() {});
    }
  }
}
