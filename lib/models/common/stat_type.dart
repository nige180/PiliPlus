import 'package:PiliPlus/common/app_icons.dart';
import 'package:material_ui/material_ui.dart' show IconData;

enum StatType {
  view(AppIcons.visibility, '观看'),
  danmaku(AppIcons.subtitlesOutlined, '弹幕'),
  like(AppIcons.likeActive, '点赞'),
  reply(AppIcons.comment, '评论'),
  follow(AppIcons.favoriteActive, '关注'),
  play(AppIcons.playCircle, '播放'),
  listen(AppIcons.headset, '播放');

  final IconData iconData;
  final String label;
  const StatType(this.iconData, this.label);
}
