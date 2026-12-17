import 'package:material_ui/material_ui.dart';

/// Rounded, single-weight icon language for app chrome and common actions.
/// Brand-specific glyphs (coin, banner, drawing tools) remain in their own
/// vector sets and are only used where they carry unique meaning.
abstract final class AppIcons {
  static const home = Icons.home_outlined;
  static const homeActive = Icons.home_rounded;
  static const dynamics = Icons.dynamic_feed_outlined;
  static const dynamicsActive = Icons.dynamic_feed_rounded;
  static const mine = Icons.person_outline_rounded;
  static const mineActive = Icons.person_rounded;

  static const search = Icons.search_rounded;
  static const close = Icons.close_rounded;
  static const back = Icons.arrow_back_rounded;
  static const messages = Icons.notifications_none_rounded;
  static const more = Icons.more_horiz_rounded;
  static const chevron = Icons.chevron_right_rounded;
  static const settings = Icons.settings_outlined;
  static const refresh = Icons.refresh_rounded;
  static const add = Icons.add_rounded;
  static const sort = Icons.sort_rounded;
  static const filter = Icons.filter_list_rounded;
  static const delete = Icons.delete_outline_rounded;
  static const expandMore = Icons.expand_more_rounded;
  static const expandLess = Icons.expand_less_rounded;
  static const importExport = Icons.import_export_rounded;
  static const logout = Icons.logout_rounded;
  static const edit = Icons.edit_outlined;

  static const download = Icons.download_rounded;
  static const history = Icons.history_rounded;
  static const favorite = Icons.star_outline_rounded;
  static const favoriteActive = Icons.star_rounded;
  static const subscription = Icons.subscriptions_outlined;
  static const watchLater = Icons.watch_later_outlined;

  static const sun = Icons.light_mode_rounded;
  static const moon = Icons.dark_mode_rounded;
  static const system = Icons.brightness_auto_rounded;

  static const privacy = Icons.privacy_tip_outlined;
  static const explore = Icons.explore_outlined;
  static const video = Icons.video_settings_outlined;
  static const gesture = Icons.touch_app_outlined;
  static const subtitles = Icons.subtitles_outlined;
  static const comment = Icons.comment_outlined;
  static const style = Icons.palette_outlined;
  static const extension = Icons.extension_outlined;
  static const cloud = Icons.cloud_sync_outlined;
  static const info = Icons.info_outline;
  static const messageRecord = Icons.message_outlined;
  static const anonymous = Icons.visibility_off_rounded;
  static const anonymousOff = Icons.visibility_rounded;
  static const accountSwitch = Icons.switch_account_outlined;
}
