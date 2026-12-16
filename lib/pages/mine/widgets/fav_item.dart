import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/models_new/fav/fav_folder/list.dart';
import 'package:PiliPlus/utils/bili_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class FavFolderItem extends StatelessWidget {
  const FavFolderItem({super.key, required this.item, required this.onPop});

  final FavFolderInfo item;
  final VoidCallback onPop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final heroTag = Utils.makeHeroTag(item.id);
    return Align(
      alignment: Alignment.topCenter,
      child: Material(
        color: theme.colorScheme.surface,
        shape: Style.cardShape(theme.colorScheme),
        clipBehavior: Clip.antiAlias,
        child: GestureDetector(
          onTap: () => Get.toNamed(
            '/favDetail',
            arguments: item,
            parameters: {'mediaId': item.id.toString(), 'heroTag': heroTag},
          )?.whenComplete(onPop),
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Hero(
                tag: heroTag,
                child: NetworkImgLayer(
                  src: item.cover,
                  width: 180,
                  height: 110,
                  borderRadius: BorderRadius.zero,
                ),
              ),
              Padding(
                padding: Style.cardContentPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: Style.cardTitleStyle.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      '共${item.mediaCount}条视频 · ${BiliUtils.isPublicFavText(item.attr)}',
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: Style.cardMetaStyle.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
