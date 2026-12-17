import 'package:PiliPlus/common/widgets/app_sheet.dart';
import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/utils/utils.dart';

import 'dart:math';

import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/widgets/dialog/report.dart';
import 'package:PiliPlus/common/widgets/pendant_avatar.dart';
import 'package:PiliPlus/common/widgets/translucent_row.dart';
import 'package:PiliPlus/http/constants.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/reply.dart';
import 'package:PiliPlus/http/user.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models/dynamics/result.dart';
import 'package:PiliPlus/pages/dynamics/controller.dart';
import 'package:PiliPlus/pages/save_panel/view.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/bili_utils.dart';
import 'package:PiliPlus/utils/color_utils.dart';
import 'package:PiliPlus/utils/date_utils.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/request_utils.dart';
import 'package:PiliPlus/utils/share_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/common/widgets/bili_official_icon.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class AuthorPanel extends StatelessWidget {
  final DynamicItemModel item;
  final bool isSave;
  final bool isDetail;
  final ValueChanged<Object>? onRemove;
  final void Function(bool isTop, Object dynId)? onSetTop;
  final VoidCallback? onBlock;
  final Future<LoadingState> Function(bool isPrivate, Object dynId)?
  onSetPubSetting;
  final VoidCallback? onEdit;
  final ValueChanged<int>? onSetReplySubject;

  const AuthorPanel({
    super.key,
    required this.item,
    this.isDetail = false,
    this.onRemove,
    this.isSave = false,
    this.onSetTop,
    this.onBlock,
    this.onSetPubSetting,
    this.onEdit,
    this.onSetReplySubject,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final moduleAuthor = item.modules.moduleAuthor!;
    final pubTime = moduleAuthor.pubTs != null
        ? isSave
              ? DateFormatUtils.format(
                  moduleAuthor.pubTs,
                  format: DateFormatUtils.longFormatDs,
                )
              : DateFormatUtils.dateFormat(moduleAuthor.pubTs)
        : moduleAuthor.pubTime;
    Widget? pubTs;
    if (pubTime != null) {
      pubTs = Text(
        '$pubTime${moduleAuthor.pubAction != null ? ' ${moduleAuthor.pubAction}' : ''}',
        style: TextStyle(
          color: theme.colorScheme.onSurfaceVariant,
          fontSize: AppTextSize.label,
          height: 1.35,
        ),
      );
      if (moduleAuthor.badgeText case final badgeText?) {
        pubTs = Wrap(
          spacing: 5,
          children: [
            pubTs,
            Text(
              badgeText,
              style: TextStyle(
                color: theme.colorScheme.secondary,
                fontSize: AppTextSize.bodySmall,
              ),
            ),
          ],
        );
      }
    }
    final children = [
      PendantAvatar(
        size: AppMetric.dynamicAvatarSize,
        moduleAuthor.face,
        pendantImage: moduleAuthor.pendant?.image,
      ),
      Flexible(
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              moduleAuthor.name!,
              maxLines: 1,
              overflow: .ellipsis,
              style: TextStyle(
                color:
                    moduleAuthor.vip != null &&
                        moduleAuthor.vip!.status > 0 &&
                        moduleAuthor.vip!.type == 2
                    ? theme.colorScheme.vipColor
                    : theme.colorScheme.onSurface,
                fontSize: AppTextSize.bodyLarge,
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
            ?pubTs,
          ],
        ),
      ),
    ];
    Widget header;
    if (moduleAuthor.type == 'AUTHOR_TYPE_NORMAL') {
      header = GestureDetector(
        onTap: () => {
          feedBack(),
          Get.toNamed('/member?mid=${moduleAuthor.mid}'),
        },
        child: TranslucentRow(spacing: 10, extraWidth: 50, children: children),
      );
    } else {
      header = Row(spacing: 10, children: children);
    }
    Widget? moreBtn = isSave
        ? null
        : SizedBox(
            width: 40,
            height: 40,
            child: IconButton(
              tooltip: '更多',
              style: const ButtonStyle(
                padding: WidgetStatePropertyAll(EdgeInsets.zero),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () => morePanel(context),
              icon: BiliOfficialIcon(
                AppIcons.moreVert,
                size: 22,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          );
    final moduleTagText = !isDetail ? item.modules.moduleTag?.text : null;
    if (moduleTagText != null) {
      header = Row(
        children: [
          Expanded(child: header),
          Container(
            padding: const .symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(
              borderRadius: const .all(.circular(4)),
              border: .all(width: 1, color: theme.colorScheme.primary),
            ),
            child: Text(
              moduleTagText,
              style: TextStyle(
                height: 1,
                fontSize: AppTextSize.label,
                color: theme.colorScheme.primary,
              ),
              strutStyle: const StrutStyle(height: 1, leading: 0, fontSize: AppTextSize.bodySmall),
            ),
          ),
          ?moreBtn,
        ],
      );
    } else if (moduleAuthor.decorate != null) {
      const height = 32.0;
      header = Stack(
        clipBehavior: .none,
        children: [
          Positioned(
            top: 0,
            right: 0,
            bottom: 0,
            child: Center(
              child: CachedNetworkImage(
                height: height,
                memCacheHeight: height.cacheSize(context),
                imageUrl: ImageUtils.safeThumbnailUrl(
                  moduleAuthor.decorate!.cardUrl,
                ),
                placeholder: (_, _) => const SizedBox.shrink(),
              ),
            ),
          ),
          if (moduleAuthor.decorate!.fan?.numStr?.isNotEmpty == true)
            Positioned(
              top: 0,
              bottom: 0,
              right: height,
              child: Center(
                child: Text(
                  moduleAuthor.decorate!.fan!.numStr!.toString(),
                  style: TextStyle(
                    height: 1,
                    fontSize: AppTextSize.label,
                    fontFamily: Assets.digitalNum,
                    color: ColourUtils.parseColor(
                      moduleAuthor.decorate!.fan!.color!,
                    ),
                  ),
                ),
              ),
            ),
          Padding(padding: const .only(right: 80), child: header),
        ],
      );
      if (moreBtn != null) {
        header = Row(
          children: [
            Expanded(child: header),
            moreBtn,
          ],
        );
      }
    } else if (moreBtn != null) {
      header = Row(
        children: [
          Expanded(child: header),
          moreBtn,
        ],
      );
    }
    return header;
  }

  void morePanel(BuildContext context) {
    String? bvid;
    try {
      String? getBvid(String? type, DynamicMajorModel? major) => switch (type) {
        'DYNAMIC_TYPE_AV' => major?.archive?.bvid,
        'DYNAMIC_TYPE_UGC_SEASON' => major?.ugcSeason?.bvid,
        _ => null,
      };
      bvid = getBvid(item.type, item.modules.moduleDynamic?.major);
      if (bvid == null && item.orig != null) {
        bvid = getBvid(
          item.orig!.type,
          item.orig!.modules.moduleDynamic?.major,
        );
      }
    } catch (_) {}
    final commentType = item.basic!.commentType;

    showAppBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxWidth: min(640, MediaQuery.shortestSideOf(context)),
      ),
      builder: (context1) {
        final theme = Theme.of(context);
        final moduleAuthor = item.modules.moduleAuthor!;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewPaddingOf(context1).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: Get.back,
                borderRadius: Style.bottomSheetRadius,
                child: SizedBox(
                  height: 35,
                  child: Center(
                    child: Container(
                      width: 32,
                      height: 3,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onSurfaceVariant,
                        borderRadius: const .all(.circular(1.5)),
                      ),
                    ),
                  ),
                ),
              ),
              if (bvid != null)
                ListTile(
                  onTap: () {
                    Get.back();
                    UserHttp.toViewLater(bvid: bvid);
                  },
                  minLeadingWidth: 0,
                  leading: const Icon(AppIcons.watchLater, size: 19),
                  title: Text(
                    '稍后再看',
                    style: theme.textTheme.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ListTile(
                onTap: () {
                  Get.back();
                  SavePanel.toSavePanel(item: item);
                },
                minLeadingWidth: 0,
                leading: const Icon(AppIcons.saveAlt, size: 19),
                title: Text(
                  '保存动态',
                  style: theme.textTheme.titleSmall!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ListTile(
                title: Text(
                  '复制动态链接',
                  style: theme.textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                leading: const Icon(AppIcons.link, size: 19),
                onTap: () {
                  Get.back();
                  Utils.copyText('${HttpString.opusBaseUrl}/${item.idStr}');
                },
                minLeadingWidth: 0,
              ),
              ListTile(
                title: Text(
                  '复制动态文案',
                  style: theme.textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                leading: const Icon(AppIcons.copy, size: 19),
                onTap: () {
                  Get.back();
                  final desc =
                      item.modules.moduleDynamic?.desc?.text ??
                      item.modules.moduleDynamic?.major?.opus?.summary?.text;
                  if (desc != null && desc.trim().isNotEmpty) {
                    Utils.copyText(desc.trim());
                  } else {
                    SmartDialog.showToast('这条动态没有可复制的文字');
                  }
                },
                minLeadingWidth: 0,
              ),
              ListTile(
                title: Text(
                  '分享动态',
                  style: theme.textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                leading: const BiliOfficialIcon(AppIcons.share, size: 19),
                onTap: () {
                  Get.back();
                  ShareUtils.shareText(
                    '${HttpString.opusBaseUrl}/${item.idStr}',
                  );
                },
                minLeadingWidth: 0,
              ),
              if (BiliUtils.isDynOrArticle(commentType) &&
                  item.modules.moduleDynamic?.major?.blocked == null)
                ListTile(
                  title: Text(
                    '分享至消息',
                    style: theme.textTheme.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  leading: const Icon(AppIcons.forwardToInbox, size: 19),
                  onTap: () {
                    Get.back();
                    try {
                      final isDyn = commentType == 17;
                      final id = isDyn ? item.idStr : item.basic!.ridStr!;
                      final source = switch (commentType) {
                        11 => 2,
                        12 => 6,
                        17 => 11,
                        _ => null,
                      };
                      if (source == null) {
                        SmartDialog.showToast('暂不支持分享该内容');
                        return;
                      }
                      final moduleDynamic = item.modules.moduleDynamic!;
                      final title =
                          moduleDynamic.desc?.text ??
                          moduleDynamic.major!.opus!.summary!.text!;
                      final thumb = isDyn
                          ? moduleAuthor.face
                          : moduleDynamic.major?.opus?.pics?.firstOrNull?.url;
                      PageUtils.pmShare(
                        context,
                        content: {
                          "id": id,
                          "title": title,
                          "headline": "",
                          "source": source,
                          if (thumb?.isNotEmpty == true) "thumb": thumb,
                          "author": moduleAuthor.name,
                          "author_id": moduleAuthor.mid.toString(),
                        },
                      );
                    } catch (e) {
                      SmartDialog.showToast(e.toString());
                    }
                  },
                  minLeadingWidth: 0,
                ),
              ListTile(
                title: Text(
                  '临时屏蔽：${moduleAuthor.name}',
                  style: theme.textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                leading: const Icon(AppIcons.visibilityOff, size: 19),
                onTap: () {
                  Get.back();
                  onBlock?.call();
                  try {
                    Get.find<DynamicsController>().tempBannedList.add(
                      moduleAuthor.mid!,
                    );
                    SmartDialog.showToast(
                      '已临时屏蔽${moduleAuthor.name}(${moduleAuthor.mid!})，重启恢复',
                    );
                  } catch (_) {}
                },
                minLeadingWidth: 0,
              ),
              if (kDebugMode || moduleAuthor.mid == Accounts.main.mid) ...[
                ListTile(
                  onTap: () {
                    Get.back();
                    RequestUtils.checkCreatedDyn(
                      id: item.idStr,
                      isManual: true,
                    );
                  },
                  minLeadingWidth: 0,
                  leading: const Icon(AppIcons.verifiedUser, size: 19),
                  title: Text(
                    '检查动态',
                    style: theme.textTheme.titleSmall!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (onSetTop != null)
                  ListTile(
                    onTap: () {
                      Get.back();
                      onSetTop!(moduleAuthor.isTop ?? false, item.idStr);
                    },
                    minLeadingWidth: 0,
                    leading: const Icon(AppIcons.verticalAlignTop, size: 19),
                    title: Text(
                      '${moduleAuthor.isTop == true ? '取消' : ''}置顶',
                      style: theme.textTheme.titleSmall!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                if (onSetReplySubject != null)
                  ListTile(
                    onTap: () async {
                      Get.back();
                      final res = await ReplyHttp.replyInteraction(
                        oid: item.basic!.commentIdStr!,
                        type: commentType!,
                      );
                      if (res case Success(:final response)) {
                        if (context.mounted) {
                          showAppDialog(
                            context: context,
                            builder: (context) {
                              final selection = response.upReplySelection;
                              final enableSelection = selection.status == 1;

                              final reply = response.upReply;
                              final enableReply = reply.status == 1;

                              return SimpleDialog(
                                clipBehavior: .hardEdge,
                                contentPadding: const .symmetric(vertical: 12),
                                children: [
                                  ListTile(
                                    dense: true,
                                    enabled: selection.canModify,
                                    title: Text(
                                      '${enableSelection ? '停止' : '开启'}评论精选',
                                      style: const TextStyle(fontSize: AppTextSize.bodyLarge),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    onTap: () {
                                      Get.back();
                                      onSetReplySubject!(
                                        enableSelection ? 2 : 1,
                                      );
                                    },
                                  ),
                                  ListTile(
                                    dense: true,
                                    enabled: reply.canModify,
                                    title: Text(
                                      '${enableReply ? '关闭' : '恢复'}评论',
                                      style: const TextStyle(fontSize: AppTextSize.bodyLarge),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    onTap: () {
                                      Get.back();
                                      onSetReplySubject!(enableReply ? 3 : 4);
                                    },
                                  ),
                                ],
                              );
                            },
                          );
                        }
                      } else {
                        res.toast();
                      }
                    },
                    minLeadingWidth: 0,
                    leading: const Icon(
                      AppIcons.markUnreadChatAltOutlined,
                      size: 19,
                    ),
                    title: Text(
                      '互动设置',
                      style: theme.textTheme.titleSmall!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                if (onSetPubSetting != null)
                  ListTile(
                    onTap: () {
                      Get.back();

                      final isPrivate = moduleAuthor.badgeText != null;
                      Future<void> onTap() async {
                        Get.back();
                        if ((await onSetPubSetting!(
                          isPrivate,
                          item.idStr,
                        )).isSuccess) {
                          if (context.mounted) {
                            (context as Element).markNeedsBuild();
                          }
                        }
                      }

                      showAppDialog(
                        context: context,
                        builder: (context) => SimpleDialog(
                          clipBehavior: Clip.hardEdge,
                          contentPadding: const .symmetric(vertical: 12),
                          children: [
                            ListTile(
                              dense: true,
                              enabled: isPrivate,
                              title: const Text(
                                '所有用户可见',
                                style: TextStyle(fontSize: AppTextSize.bodyLarge),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: onTap,
                            ),
                            ListTile(
                              dense: true,
                              enabled: !isPrivate,
                              title: const Text(
                                '仅自己可见',
                                style: TextStyle(fontSize: AppTextSize.bodyLarge),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: onTap,
                            ),
                          ],
                        ),
                      );
                    },
                    minLeadingWidth: 0,
                    leading: const Icon(AppIcons.visibility, size: 19),
                    title: Text(
                      '可见范围',
                      style: theme.textTheme.titleSmall!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                if (onEdit != null)
                  ListTile(
                    onTap: () {
                      Get.back();
                      onEdit!();
                    },
                    minLeadingWidth: 0,
                    leading: const Icon(AppIcons.editNote, size: 19),
                    title: Text(
                      '编辑动态',
                      style: theme.textTheme.titleSmall!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                if (onRemove != null)
                  ListTile(
                    onTap: () {
                      Get.back();
                      showAppDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text(
                            '确定删除该动态?',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          actions: [
                            TextButton(
                              onPressed: Get.back,
                              child: Text(
                                '取消',
                                style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Get.back();
                                onRemove!(item.idStr);
                              },
                              child: const Text('确定'),
                            ),
                          ],
                        ),
                      );
                    },
                    minLeadingWidth: 0,
                    leading: Icon(
                      AppIcons.delete,
                      color: theme.colorScheme.error,
                      size: 19,
                    ),
                    title: Text(
                      '删除',
                      style: theme.textTheme.titleSmall!.copyWith(
                        color: theme.colorScheme.error,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              if (!Accounts.main.isLogin)
                ListTile(
                  title: Text(
                    '屏蔽',
                    style: TextStyle(
                      fontSize: AppTextSize.bodyLarge,
                      color: theme.colorScheme.error,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  leading: Icon(
                    AppIcons.errorOutline,
                    size: 19,
                    color: theme.colorScheme.error,
                  ),
                  onTap: () {
                    Get.back();
                    Pref.setBlackMid(moduleAuthor.mid!);
                    SmartDialog.showToast('屏蔽成功');
                  },
                  minLeadingWidth: 0,
                )
              else
                ListTile(
                  title: Text(
                    '举报',
                    style: theme.textTheme.titleSmall!.copyWith(
                      color: theme.colorScheme.error,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  leading: Icon(
                    AppIcons.errorOutline,
                    size: 19,
                    color: theme.colorScheme.error,
                  ),
                  onTap: () {
                    Get.back();
                    autoWrapReportDialog(
                      context,
                      mid: () => moduleAuthor.mid!,
                      ReportOptions.dynamicReport,
                      (reasonType, reasonDesc, banUid) {
                        if (banUid) {
                          VideoHttp.relationMod(
                            mid: moduleAuthor.mid!,
                            act: 5,
                            reSrc: 11,
                          );
                        }
                        return UserHttp.dynamicReport(
                          mid: moduleAuthor.mid!,
                          dynId: item.idStr,
                          reasonType: reasonType,
                          reasonDesc: reasonDesc,
                        );
                      },
                    );
                  },
                  minLeadingWidth: 0,
                ),
              const Divider(thickness: 0.1, height: 1),
              ListTile(
                onTap: Get.back,
                minLeadingWidth: 0,
                dense: true,
                title: Text(
                  '取消',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
