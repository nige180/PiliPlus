import 'package:PiliPlus/common/widgets/app_sheet.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/widgets/flutter/list_tile.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/http/login.dart';
import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/about/view.dart';
import 'package:PiliPlus/pages/login/controller.dart';
import 'package:PiliPlus/pages/setting/common_setting.dart';
import 'package:PiliPlus/pages/setting/widgets/multi_select_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/setting_style.dart';
import 'package:PiliPlus/pages/webdav/view.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:PiliPlus/common/widgets/bili_official_icon.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

class _SettingsModel {
  final SettingType type;
  final String? subtitle;
  final Widget icon;
  final int accent;

  const _SettingsModel({
    required this.type,
    this.subtitle,
    required this.icon,
    this.accent = 0,
  });
}

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  late SettingType _type = .privacySetting;
  final RxBool _noAccount = Accounts.account.isEmpty.obs;
  late bool _isPortrait;
  late ThemeData theme;

  static const List<_SettingsModel> _items = [
    _SettingsModel(
      type: .privacySetting,
      subtitle: '账号、黑名单',
      icon: Icon(AppIcons.privacy),
      accent: 0,
    ),
    _SettingsModel(
      type: .recommendSetting,
      subtitle: '推荐来源（web/app）、刷新保留内容、过滤器',
      icon: Icon(AppIcons.explore),
      accent: 2,
    ),
    _SettingsModel(
      type: .videoSetting,
      subtitle: '画质、音质、解码、缓冲、音频输出等',
      icon: Icon(AppIcons.video),
      accent: 1,
    ),
    _SettingsModel(
      type: .playSetting,
      subtitle: '双击/长按、全屏、后台播放、弹幕、字幕、底部进度条等',
      icon: Icon(AppIcons.gesture),
      accent: 0,
    ),
    _SettingsModel(
      type: .dmSetting,
      subtitle: '点击弹幕、弹幕行高、彩色弹幕、合并弹幕',
      icon: Icon(AppIcons.subtitles),
      accent: 2,
    ),
    _SettingsModel(
      type: .replySetting,
      subtitle: '过滤、屏蔽、记录、默认展示等',
      icon: BiliOfficialIcon(AppIcons.comment),
      accent: 1,
    ),
    _SettingsModel(
      type: .dynSetting,
      subtitle: '过滤、屏蔽、默认展示等',
      icon: Icon(AppIcons.dynamics),
      accent: 0,
    ),
    _SettingsModel(
      type: .styleSetting,
      subtitle: '横屏适配（平板）、侧栏、列宽、首页、动态红点、主题、字号、图片、帧率等',
      icon: Icon(AppIcons.style),
      accent: 2,
    ),
    _SettingsModel(
      type: .extraSetting,
      subtitle: '震动、搜索、收藏、ai、评论、动态、代理、更新检查等',
      icon: Icon(AppIcons.extension),
      accent: 1,
    ),
    _SettingsModel(
      type: .webdavSetting,
      icon: Icon(AppIcons.cloud),
      accent: 0,
    ),
    _SettingsModel(type: .about, icon: Icon(AppIcons.info), accent: 1),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    theme = Theme.of(context);
    _isPortrait = MediaQuery.isPortraitOf(context);
  }

  @override
  Widget build(BuildContext context) {
    return SimpleScaffold(
      appBar: AppBar(title: _isPortrait ? const Text('设置') : Text(_type.title)),
      body: ViewSafeArea(
        child: _isPortrait
            ? _buildList(theme)
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: _buildList(theme)),
                  VerticalDivider(
                    width: 1,
                    color: theme.colorScheme.outlineVariant,
                  ),
                  Expanded(
                    flex: 6,
                    child: switch (_type) {
                      .webdavSetting => const WebDavSettingPage(
                        showAppBar: false,
                      ),
                      .about => const AboutPage(showAppBar: false),
                      _ => CommonSetting(settingType: _type, showAppBar: false),
                    },
                  ),
                ],
              ),
      ),
    );
  }

  @override
  void dispose() {
    _noAccount.close();
    super.dispose();
  }

  void _toPage(SettingType type) {
    if (_isPortrait) {
      Get.to(
        () => switch (type) {
          .webdavSetting => const WebDavSettingPage(),
          .about => const AboutPage(),
          _ => CommonSetting(settingType: type),
        },
      );
    } else {
      _type = type;
      setState(() {});
    }
  }

  ({Color bg, Color fg}) _accent(ThemeData theme, int index) {
    final c = theme.colorScheme;
    return switch (index % 3) {
      0 => (bg: c.primaryContainer, fg: c.onPrimaryContainer),
      1 => (bg: c.secondaryContainer, fg: c.onSecondaryContainer),
      _ => (bg: c.tertiaryContainer, fg: c.onTertiaryContainer),
    };
  }

  Widget _categoryTile(_SettingsModel item) {
    final selected = !_isPortrait && item.type == _type;
    final colors = theme.colorScheme;
    final accent = _accent(theme, item.accent);
    final foreground = selected
        ? colors.onSecondaryContainer
        : colors.onSurface;
    return ListTile(
      selected: selected,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      minVerticalPadding: 8,
      titleAlignment: ListTileTitleAlignment.center,
      selectedColor: colors.onSecondaryContainer,
      selectedTileColor: colors.secondaryContainer,
      onTap: () => _toPage(item.type),
      leading: SettingStyle.iconTile(
        theme,
        item.icon,
        backgroundColor: selected
            ? colors.onSecondaryContainer.withValues(alpha: .10)
            : accent.bg,
        foregroundColor: selected ? colors.onSecondaryContainer : accent.fg,
      ),
      title: Text(
        item.type.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: SettingStyle.title(
          theme,
          strong: selected,
        ).copyWith(color: foreground),
      ),
      subtitle: item.subtitle == null
          ? null
          : Text(
              item.subtitle!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: SettingStyle.subtitle(theme).copyWith(
                color: selected ? foreground : colors.onSurfaceVariant,
              ),
            ),
      trailing: _isPortrait ? SettingStyle.chevron(theme) : null,
    );
  }

  Widget _groupCard(List<Widget> rows) {
    final colors = theme.colorScheme;
    final cardColor = theme.cardTheme.color ?? colors.surface;
    return Material(
      color: cardColor,
      shape: Style.cardShape(colors, radius: Style.sectionRadius),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: .6,
                indent: 62,
                endIndent: 16,
                color: colors.outlineVariant,
              ),
            rows[i],
          ],
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 18, 8, 8),
    child: Row(
      children: [
        Container(
          width: 3,
          height: 12,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(AppMetric.hairlineRadius),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontSize: AppTextSize.label,
            height: 1.3,
            fontWeight: FontWeight.w600,
            letterSpacing: .4,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );

  Widget _actionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    final colors = theme.colorScheme;
    final foreground = color ?? colors.onSurfaceVariant;
    return ListTile(
      contentPadding: SettingStyle.rowPadding,
      minVerticalPadding: 10,
      onTap: onTap,
      leading: SettingStyle.iconTile(
        theme,
        Icon(icon),
        backgroundColor: color == null
            ? colors.surfaceContainerHigh
            : color.withValues(alpha: .12),
        foregroundColor: foreground,
      ),
      title: Text(
        title,
        style: SettingStyle.title(
          theme,
        ).copyWith(color: color ?? colors.onSurface),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: SettingStyle.chevron(theme),
    );
  }

  Widget _buildList(ThemeData theme) {
    final padding = MediaQuery.viewPaddingOf(context);
    final settingsRows = _items
        .take(_items.length - 1)
        .map(_categoryTile)
        .toList();
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppMetric.pagePadding,
        10,
        16,
        padding.bottom + 110,
      ),
      children: [
        _buildSearchItem(theme),
        _sectionLabel('设置'),
        _groupCard(settingsRows),
        const SizedBox(height: 8),
        _sectionLabel('账号与关于'),
        Obx(
          () => _groupCard([
            _actionTile(
              icon: AppIcons.accountSwitch,
              title: '切换账号',
              onTap: () => LoginPageController.switchAccountDialog(context),
            ),
            if (!_noAccount.value)
              _actionTile(
                icon: AppIcons.logout,
                title: '退出登录',
                color: theme.colorScheme.error,
                onTap: () => _logoutDialog(context),
              ),
            _categoryTile(_items.last),
          ]),
        ),
      ],
    );
  }

  Future<void> _removeAccounts(Set<LoginAccount> accounts) async {
    await Accounts.deleteAll(accounts);
    if (mounted) _noAccount.value = Accounts.account.isEmpty;
  }

  static Future<LoginAccount?> _logoutWrapper(LoginAccount account) async {
    try {
      final res = await LoginHttp.logout(account);
      return res.isSuccess ? account : null;
    } catch (e, s) {
      Utils.reportError(e, s);
      return null;
    }
  }

  Future<void> _logoutDialog(BuildContext context) async {
    final result = await showDialog<Set<LoginAccount>>(
      context: context,
      builder: (context) => MultiSelectDialog<LoginAccount>(
        title: '选择要登出的账号uid',
        initValues: const Iterable.empty(),
        values: {for (final i in Accounts.account.values) i: i.mid.toString()},
      ),
    );
    if (!context.mounted || result == null || result.isEmpty) return;

    showAppDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('提示'),
          content: Text(
            "确认要退出以下账号登录吗\n\n${result.map((i) => i.mid).join('\n')}",
          ),
          actions: [
            TextButton(
              onPressed: Get.back,
              child: Text(
                '点错了',
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
            TextButton(
              onPressed: () {
                Get.back();
                _removeAccounts(result);
              },
              child: Text(
                '仅登出',
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
            TextButton(
              onPressed: () async {
                SmartDialog.showLoading();
                final res = await Future.wait(result.map(_logoutWrapper));
                SmartDialog.dismiss();
                final logoutAccounts = res.nonNulls.toSet();
                if (logoutAccounts.isEmpty) {
                  SmartDialog.showToast('所选账号均退出登录失败');
                } else {
                  Get.back();
                  _removeAccounts(logoutAccounts);
                  if (logoutAccounts.length != result.length) {
                    result.removeWhere(logoutAccounts.contains);
                    SmartDialog.showToast(
                      '账号 ${result.map((i) => i.mid).join(",")} 退出登录失败',
                    );
                  }
                }
              },
              child: const Text('确认'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchItem(ThemeData theme) {
    final colors = theme.colorScheme;
    final cardColor = theme.cardTheme.color ?? colors.surface;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: Style.pillRadius,
        border: Border.all(
          color: colors.outlineVariant,
          width: AppMetric.cardBorderWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: colors.brightness == Brightness.dark ? .22 : .04,
            ),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => Get.toNamed('/settingsSearch'),
          borderRadius: Style.pillRadius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
              child: Row(
                spacing: 10,
                children: [
                  Icon(
                    AppIcons.search,
                    size: 20,
                    color: colors.primary,
                  ),
                  Expanded(
                    child: Text(
                      '搜索设置',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: AppTextSize.bodyLarge,
                        height: 1.35,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHigh,
                      borderRadius: Style.pillRadius,
                    ),
                    child: Text(
                      '搜索',
                      style: TextStyle(
                        fontSize: AppTextSize.caption,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
