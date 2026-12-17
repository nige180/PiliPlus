import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/atlas/components.dart';
import 'package:PiliPlus/common/app_icons.dart';

import 'dart:convert';

import 'package:PiliPlus/common/widgets/dialog/export_import.dart';
import 'package:PiliPlus/common/widgets/disabled_icon.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/sliver_wrap.dart';
import 'package:PiliPlus/common/widgets/view_insets_safe_area.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models_new/search/search_rcmd/data.dart';
import 'package:PiliPlus/pages/search/controller.dart';
import 'package:PiliPlus/pages/search/widgets/hot_keyword.dart';
import 'package:PiliPlus/pages/search/widgets/search_text.dart';
import 'package:PiliPlus/utils/em.dart' show Em;
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _tag = Utils.generateRandomString(6);
  late final SSearchController _searchController;
  late ThemeData theme;
  late bool isPortrait;
  late EdgeInsets padding;

  @override
  void initState() {
    super.initState();
    _searchController = Get.put(SSearchController(_tag), tag: _tag);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    theme = Theme.of(context);
    padding = MediaQuery.viewPaddingOf(context);
    isPortrait = MediaQuery.isPortraitOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final trending = _searchController.enableTrending
        ? _buildHotSearch()
        : null;
    final rcmd = _searchController.enableSearchRcmd
        ? _buildHotSearch(isTrending: false)
        : null;

    return SimpleScaffold(
      appBar: _buildAppBar,
      body: Padding(
        padding: .only(left: padding.left, right: padding.right),
        child: ViewInsetsSafeArea(
          child: CustomScrollView(
            slivers: [
              if (_searchController.searchSuggestion) _buildSearchSuggest(),
              if (isPortrait) ...[
                ?trending,
                _buildHistory,
                ?rcmd,
              ] else if (trending != null || rcmd != null)
                SliverCrossAxisGroup(
                  slivers: [
                    SliverMainAxisGroup(slivers: [?trending, ?rcmd]),
                    _buildHistory,
                  ],
                )
              else
                _buildHistory,
              SliverPadding(padding: .only(bottom: padding.bottom)),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget get _buildAppBar => AppBar(
    scrolledUnderElevation: 0,
    surfaceTintColor: Colors.transparent,
    actions: [
      Obx(
        () => _searchController.showUidBtn.value
            ? IconButton(
                tooltip: 'UID搜索用户',
                icon: const Icon(AppIcons.mine),
                onPressed: () => Get.toNamed(
                  '/member?mid=${_searchController.controller.text}',
                ),
              )
            : const SizedBox.shrink(),
      ),
      const SizedBox(width: 4),
    ],
    titleSpacing: 4,
    title: AtlasQuery(
      controller: _searchController.controller,
      focus: _searchController.searchFocusNode,
      hint: _searchController.hintText ?? '搜索视频、用户或番剧',
      change: _searchController.onChange,
      submit: _searchController.submit,
      clear: _searchController.onClear,
    ),
  );

  Widget _buildSearchSuggest() => Obx(() {
    final terms = _searchController.searchSuggestList
        .where((item) => item.term?.isNotEmpty == true)
        .toList(growable: false);
    if (terms.isEmpty || _searchController.controller.text.isEmpty)
      return const SliverToBoxAdapter();
    return SliverList.builder(
      itemCount: terms.length,
      itemBuilder: (context, index) {
        final item = terms[index];
        return AtlasResultRow(
          onTap: () =>
              _searchController.onClickKeyword(item.term!, clearSuggest: false),
          title: Text.rich(
            TextSpan(
              children: [
                for (final part in Em.regTitle(item.textRich))
                  TextSpan(
                    text: part.text,
                    style: part.isEm
                        ? TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          )
                        : null,
                  ),
              ],
            ),
          ),
        );
      },
    );
  });

  Widget _buildHotSearch({bool isTrending = true}) {
    final text = Text(
      isTrending ? '大家都在搜' : '搜索发现',
      strutStyle: const StrutStyle(leading: 0, height: 1),
      style: theme.textTheme.titleMedium!.copyWith(
        height: 1,
        fontWeight: .bold,
      ),
    );
    final action = theme.colorScheme.primary;
    return SliverPadding(
      padding: .fromLTRB(
        10,
        !isTrending && (isPortrait || _searchController.enableTrending)
            ? 4
            : 20,
        10,
        20,
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverPadding(
            padding: const .fromLTRB(6, 0, 6, 6),
            sliver: SliverToBoxAdapter(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                runSpacing: 2,
                children: [
                  isTrending
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            text,
                            const SizedBox(width: 14),
                            TextButton(
                              onPressed: () => Get.toNamed('/searchTrending'),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('完整榜单', style: TextStyle(color: action)),
                                  Icon(
                                    size: 18,
                                    AppIcons.chevron,
                                    color: action,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : text,
                  TextButton.icon(
                    onPressed: isTrending
                        ? _searchController.queryTrendingList
                        : _searchController.queryRecommendList,
                    icon: Icon(AppIcons.refresh, size: 18, color: action),
                    label: Text('刷新', style: TextStyle(color: action)),
                  ),
                ],
              ),
            ),
          ),
          Obx(
            () => _buildHotKey(
              isTrending
                  ? _searchController.trendingState.value
                  : _searchController.recommendData.value,
              isTrending,
            ),
          ),
        ],
      ),
    );
  }

  late final mainAxisExtent = 16 + MediaQuery.textScalerOf(context).scale(14);
  bool _showAllHistory = false;

  Widget get _buildHistory => Obx(() {
    final items = _searchController.historyList.toList(growable: false);
    if (items.isEmpty) return const SliverToBoxAdapter();
    final count = _showAllHistory || items.length <= 4 ? items.length : 4;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppMetric.pagePadding, 12, 8, 4),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('搜索历史', style: theme.textTheme.titleMedium),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _recordBtn,
                    _exportBtn,
                    IconButton(
                      tooltip: '清空历史',
                      onPressed: _searchController.onClearHistory,
                      icon: const Icon(AppIcons.delete),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SliverList.builder(
          itemCount: count,
          itemBuilder: (context, index) {
            final term = items[index];
            return AtlasResultRow(
              history: true,
              title: Text(term),
              onTap: () => _searchController.onClickKeyword(term),
              onLongPress: () => _searchController.onLongSelect(term),
              onCopy: () => Utils.copyText(term),
            );
          },
        ),
        if (items.length > 4)
          SliverToBoxAdapter(
            child: TextButton.icon(
              onPressed: () =>
                  setState(() => _showAllHistory = !_showAllHistory),
              icon: Icon(
                _showAllHistory ? AppIcons.expandLess : AppIcons.expandMore,
              ),
              label: Text(_showAllHistory ? '收起历史' : '查看全部历史（${items.length}）'),
            ),
          ),
      ],
    );
  });

  Widget get _recordBtn => Obx(() {
    bool enable = _searchController.recordSearchHistory.value;
    return IconButton(
      tooltip: enable ? '记录搜索' : '无痕搜索',
      icon: DisabledIcon(disable: !enable, child: Icon(AppIcons.history)),
      onPressed: () {
        enable = !enable;
        _searchController.recordSearchHistory.value = enable;
        GStorage.setting.put(SettingBoxKey.recordSearchHistory, enable);
      },
    );
  });

  Widget get _exportBtn => IconButton(
    tooltip: '导入/导出历史记录',
    icon: const Icon(AppIcons.importExport),
    onPressed: () => showImportExportDialog<List>(
      context,
      title: '历史记录',
      localFileName: () => 'search',
      onExport: () => jsonEncode(_searchController.historyList),
      onImport: (json) {
        final list = List<String>.from(json);
        _searchController.historyList.value = list;
        GStorage.historyWord.put('cacheList', list);
      },
    ),
  );

  Widget _buildHotKey(
    LoadingState<SearchRcmdData> loadingState,
    bool isTrending,
  ) {
    return switch (loadingState) {
      Success(:final response) when (response.list?.isNotEmpty ?? false) =>
        SliverHotKeyword(
          hotSearchList: response.list!,
          onClick: _searchController.onClickKeyword,
        ),
      Error(:final errMsg) => HttpError(
        safeArea: false,
        errMsg: errMsg,
        onReload: isTrending
            ? _searchController.queryTrendingList
            : _searchController.queryRecommendList,
      ),
      _ => const SliverToBoxAdapter(),
    };
  }
}
