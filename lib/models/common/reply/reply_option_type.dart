import 'package:PiliPlus/common/app_icons.dart';
import 'package:material_ui/material_ui.dart';

enum ReplyOptionType {
  allow('允许评论'),
  close('关闭评论'),
  choose('精选评论'),
  ;

  final String title;
  const ReplyOptionType(this.title);

  IconData get iconData => switch (this) {
    ReplyOptionType.allow => AppIcons.comment,
    ReplyOptionType.close => AppIcons.commentOff,
    ReplyOptionType.choose => AppIcons.commentProcessing,
  };
}
