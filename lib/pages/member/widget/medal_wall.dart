import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/pendant_avatar.dart';
import 'package:PiliPlus/models_new/live/live_medal_wall/data.dart';
import 'package:PiliPlus/pages/member/widget/medal_widget.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:material_ui/material_ui.dart';

class MedalWall extends StatelessWidget {
  const MedalWall({super.key, required this.response});

  final MedalWallData response;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    return AlertDialog(
      clipBehavior: .hardEdge,
      title: const Text('粉丝勋章墙'),
      contentPadding: const .symmetric(vertical: 16),
      constraints: const BoxConstraints(
        minWidth: 380,
        maxWidth: 380,
        maxHeight: 460,
      ),
      content: SizedBox(
        height: (140 + response.list!.length * 60).clamp(220, 380).toDouble(),
        child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Center(
              child: NetworkImgLayer(
                src: response.icon,
                width: 50,
                height: 50,
                type: .avatar,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const .only(top: 5),
              child: Center(child: Text(response.name!)),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: const .only(top: 5, bottom: 8),
                child: Text.rich(
                  style: TextStyle(
                    fontSize: AppTextSize.bodySmall,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  TextSpan(
                    children: [
                      const TextSpan(text: '共拥有 '),
                      TextSpan(
                        text: response.count.toString(),
                        style: TextStyle(
                          fontSize: AppTextSize.body,
                          color: colorScheme.primary,
                        ),
                      ),
                      const TextSpan(text: ' 枚粉丝勋章'),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverList.builder(
            itemCount: response.list!.length,
            itemBuilder: (context, index) {
              final item = response.list![index];
              final uinfoMedal = item.uinfoMedal!;
              final isLiving = item.liveStatus == 1;
              return ListTile(
                onTap: () {
                  feedBackSelection();
                  if (isLiving) {
                    PiliScheme.routePushFromUrl(item.link!);
                  } else {
                    PageUtils.toDupNamed('/member?mid=${uinfoMedal.ruid}');
                  }
                },
                dense: true,
                visualDensity: .compact,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                leading: PendantAvatar(
                  item.targetIcon,
                  size: 38,
                  officialType: switch (item.official) {
                    1 => 0,
                    2 => 1,
                    _ => null,
                  },
                  onTap: isLiving
                      ? () => PageUtils.toDupNamed(
                          '/member?mid=${uinfoMedal.ruid}',
                        )
                      : null,
                ),
                title: Row(
                  children: [
                    Flexible(
                      child: Text(
                        item.targetName!,
                        maxLines: 1,
                        overflow: .ellipsis,
                        style: const TextStyle(height: 1, fontSize: AppTextSize.bodyLarge),
                      ),
                    ),
                    if (isLiving)
                      Padding(
                        padding: const .only(left: 4),
                        child: Image.asset(
                          Assets.livingChart,
                          height: 16,
                          cacheHeight: 16.cacheSize(context),
                          color: colorScheme.primary,
                        ),
                      ),
                    Padding(
                      padding: const .only(left: 8),
                      child: MedalWidget.fromMedalInfo(medal: uinfoMedal),
                    ),
                  ],
                ),
                trailing: item.medalInfo!.wearingStatus == 1
                    ? const MedalWearingBadge()
                    : null,
              );
            },
          ),
        ],
      ),
      ),
    );
  }
}
