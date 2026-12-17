import 'package:PiliPlus/common/widgets/app_sheet.dart';
// 内容
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/image_grid/image_grid_view.dart';
import 'package:PiliPlus/common/widgets/selection_text.dart';
import 'package:PiliPlus/common/widgets/text_more/text_more.dart';
import 'package:PiliPlus/models/dynamics/result.dart';
import 'package:PiliPlus/pages/dynamics/widgets/rich_node_panel.dart';
import 'package:PiliPlus/utils/extension/iterable_ext.dart';
import 'package:PiliPlus/utils/extension/selectable_region_ext.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:collection/collection.dart' show IterableExtension;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

part 'package:PiliPlus/common/widgets/context_menu/dyn_menu_helper.dart';

Widget content(
  BuildContext context, {
  required int floor,
  required ThemeData theme,
  required DynamicItemModel item,
  required bool isSave,
  required bool isDetail,
}) {
  TextSpan? richNodes = richNode(
    context,
    theme: theme,
    floor: floor,
    isDetail: isDetail,
    isSave: isSave,
    item: item,
  );
  final moduleDynamic = item.modules.moduleDynamic;
  final pics = moduleDynamic?.major?.opus?.pics;
  final text =
      moduleDynamic?.desc?.text ?? moduleDynamic?.major?.opus?.summary?.text;
  return Padding(
    padding: floor == 1
        ? const EdgeInsets.fromLTRB(
            AppMetric.dynamicPadH,
            0,
            AppMetric.dynamicPadH,
            10,
          )
        : const EdgeInsets.fromLTRB(0, 2, 0, 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (moduleDynamic?.topic case final topic?)
          GestureDetector(
            onTap: () => Get.toNamed(
              '/dynTopic',
              parameters: {
                'id': topic.id!.toString(),
                'name': topic.name!,
              },
            ),
            child: Text.rich(
              TextSpan(
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Icon(
                        size: 16,
                        AppIcons.topic,
                        color: theme.colorScheme.blue,
                      ),
                    ),
                  ),
                  TextSpan(text: topic.name),
                ],
              ),
              style: TextStyle(
                fontSize: floor != 1
                    ? 13.5
                    : isDetail && !isSave
                    ? 15.5
                    : 14.5,
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.blue,
              ),
            ),
          ),
        if (richNodes != null)
          isDetail && floor == 1
              ? SelectionText.rich(
                  richNodes,
                  style: isSave
                      ? const TextStyle(fontSize: AppTextSize.title)
                      : const TextStyle(fontSize: AppTextSize.titleLarge),
                  contextMenuBuilder: text == null || text.isEmpty
                      ? null
                      : (_, state) => dynTextMenuBuilder(
                          state,
                          text,
                          item.modules.moduleDynamic,
                        ),
                )
              : TextMore.rich(
                  style: floor == 1
                      ? TextStyle(
                          fontSize: AppTextSize.bodyLarge,
                          height: 1.5,
                          color: theme.colorScheme.onSurface,
                        )
                      : TextStyle(
                          fontSize: AppTextSize.body,
                          height: 1.5,
                          color: theme.colorScheme.onSurface,
                        ),
                  richNodes,
                  maxLines: isSave ? null : 6,
                  onShowMore: () => PageUtils.pushDynDetail(item, isPush: true),
                  primary: theme.colorScheme.primary,
                ),
        if (pics != null && pics.isNotEmpty)
          ImageGridView(
            fullScreen: true,
            picArr: pics
                .map(
                  (item) => ImageModel(
                    width: item.width,
                    height: item.height,
                    url: item.url ?? '',
                    liveUrl: item.liveUrl,
                  ),
                )
                .toList(),
          ),
      ],
    ),
  );
}
