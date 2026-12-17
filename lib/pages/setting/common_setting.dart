import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:material_ui/material_ui.dart';

class CommonSetting extends StatefulWidget {
  const CommonSetting({
    super.key,
    required this.settingType,
    this.showAppBar = true,
  });

  final bool showAppBar;
  final SettingType settingType;

  @override
  State<CommonSetting> createState() => _CommonSettingState();
}

class _CommonSettingState extends State<CommonSetting> {
  late EdgeInsets padding;
  late List<SettingsModel> settings;

  void _initSetting() {
    settings = widget.settingType.settings;
  }

  @override
  void initState() {
    super.initState();
    _initSetting();
  }

  @override
  void didUpdateWidget(CommonSetting oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.settingType != oldWidget.settingType) {
      _initSetting();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    padding = MediaQuery.viewPaddingOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final showAppBar = widget.showAppBar;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final cardColor = theme.cardTheme.color ?? colors.surface;
    return SimpleScaffold(
      appBar: showAppBar
          ? AppBar(
              title: Text(
                widget.settingType.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            )
          : null,
      body: ListView(
        key: ValueKey(widget.settingType),
        padding: EdgeInsets.fromLTRB(
          16 + (showAppBar ? padding.left : 0),
          12,
          16 + (showAppBar ? padding.right : 0),
          padding.bottom + 110,
        ),
        children: [
          Material(
            color: cardColor,
            shape: Style.cardShape(colors, radius: Style.sectionRadius),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < settings.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: .6,
                      indent: 62,
                      endIndent: 16,
                      color: colors.outlineVariant,
                    ),
                  settings[i].widget,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
