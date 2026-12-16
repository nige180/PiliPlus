import 'package:material_ui/material_ui.dart' show IconData, Icons;

enum StatType {
  view(Icons.visibility_rounded, '观看'),
  danmaku(Icons.subtitles_outlined, '弹幕'),
  like(Icons.thumb_up_rounded, '点赞'),
  reply(Icons.comment_rounded, '评论'),
  follow(Icons.favorite_rounded, '关注'),
  play(Icons.play_circle_outlined, '播放'),
  listen(Icons.headset_rounded, '播放');

  final IconData iconData;
  final String label;
  const StatType(this.iconData, this.label);
}
