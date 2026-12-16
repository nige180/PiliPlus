import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/models_new/later/list.dart';
import 'package:PiliPlus/pages/later/widgets/video_card_h_later.dart'
    show onPushLater;
import 'package:material_ui/material_ui.dart';

class MineLaterItem extends StatelessWidget {
  const MineLaterItem({super.key, required this.item, required this.onPop});

  final LaterItemModel item;
  final VoidCallback onPop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: Material(
        color: theme.colorScheme.surface,
        shape: Style.cardShape(theme.colorScheme),
        clipBehavior: Clip.antiAlias,
        child: GestureDetector(
          onTap: () => onPushLater(item).whenComplete(onPop),
          behavior: .opaque,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                clipBehavior: .none,
                children: [
                  NetworkImgLayer(
                    src: item.pic,
                    width: 180,
                    height: 110,
                    borderRadius: BorderRadius.zero,
                  ),
                  ?item.label,
                  ...item.progressIndicator(ColorScheme.of(context)),
                ],
              ),
              Padding(
                padding: Style.cardContentPadding,
                child: Text(
                '${item.title}',
                  maxLines: 2,
                  overflow: .ellipsis,
                  style: Style.cardTitleStyle.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
