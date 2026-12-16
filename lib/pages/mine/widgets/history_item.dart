import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/models_new/history/list.dart';
import 'package:PiliPlus/pages/history/widgets/item.dart' show onPushHistory;
import 'package:material_ui/material_ui.dart';

class MineHistoryItem extends StatelessWidget {
  const MineHistoryItem({super.key, required this.item, required this.onPop});

  final HistoryItemModel item;
  final VoidCallback onPop;

  @override
  Widget build(BuildContext context) {
    final hasDuration = item.hasDuration;
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: Material(
        color: theme.colorScheme.surface,
        shape: Style.cardShape(theme.colorScheme),
        clipBehavior: Clip.antiAlias,
        child: GestureDetector(
          onTap: () => onPushHistory(item).whenComplete(onPop),
          behavior: .opaque,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                clipBehavior: .none,
                children: [
                  NetworkImgLayer(
                    src: item.cover,
                    width: 180,
                    height: 110,
                    borderRadius: BorderRadius.zero,
                  ),
                  if (hasDuration)
                    ...item.progressIndicator(ColorScheme.of(context)),
                  ?item.label,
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
