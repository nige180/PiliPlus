import 'package:PiliPlus/common/design_tokens.dart';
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
    return SimpleScaffold(
      appBar: showAppBar ? AppBar(title: Text(widget.settingType.title)) : null,
      body: ListView.separated(
        key: ValueKey(widget.settingType),
        padding: EdgeInsets.fromLTRB(
          AppMetric.cardGap + (showAppBar ? padding.left : 0),
          AppMetric.cardGap,
          AppMetric.cardGap + (showAppBar ? padding.right : 0),
          padding.bottom + 100,
        ),
        itemCount: settings.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppMetric.cardGap),
        itemBuilder: (context, index) => Material(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          shape: Style.cardShape(Theme.of(context).colorScheme),
          clipBehavior: Clip.antiAlias,
          child: settings[index].widget,
        ),
      ),
    );
  }
}
