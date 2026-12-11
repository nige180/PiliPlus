import 'package:PiliPlus/common/widgets/bili_icon.dart';
import 'package:material_ui/material_ui.dart' show IconData, Icons;

enum StatType {
  view(Icons.remove_red_eye_outlined, '观看', BiliIcon.playCount),
  danmaku(Icons.subtitles_outlined, '弹幕', BiliIcon.danmakuCount),
  like(Icons.thumb_up_outlined, '点赞', BiliIcon.like),
  reply(Icons.comment_outlined, '评论', null),
  follow(Icons.favorite_border, '关注', BiliIcon.favorite),
  play(Icons.play_circle_outlined, '播放', BiliIcon.playCount),
  listen(Icons.headset_outlined, '播放', BiliIcon.listen),
  ;

  final IconData iconData;
  final String label;

  /// 官方客户端图标（有则优先使用位图，保证与官方 1:1）。
  final BiliIcon? biliIcon;

  const StatType(this.iconData, this.label, [this.biliIcon]);
}
