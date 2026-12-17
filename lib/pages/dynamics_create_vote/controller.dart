import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/http/dynamics.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/msg.dart';
import 'package:PiliPlus/models/dynamics/vote_model.dart';
import 'package:PiliPlus/services/draft_service.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter/widgets.dart' show Text;
import 'package:get/get.dart';

class CreateVoteController extends GetxController {
  CreateVoteController(this.voteId);
  final int? voteId;

  String key = Utils.generateRandomString(6);
  final RxString title = ''.obs;
  final RxString desc = ''.obs;
  final RxInt type = 0.obs;
  final RxList<Option> options = <Option>[
    Option(optDesc: '', imgUrl: ''),
    Option(optDesc: '', imgUrl: ''),
  ].obs;
  final RxInt choiceCnt = 1.obs;
  final now = DateTime.now();
  late final end = now.copyWith(day: now.day + 90);
  late Rx<DateTime> endtime;
  final RxBool canCreate = false.obs;

  void updateCanCreate() {
    if (type.value == 0) {
      canCreate.value =
          title.value.isNotEmpty &&
          options.every((e) => e.optDesc?.isNotEmpty == true);
    } else {
      canCreate.value =
          title.value.isNotEmpty &&
          options.every(
            (e) =>
                e.optDesc?.isNotEmpty == true && e.imgUrl?.isNotEmpty == true,
          );
    }
  }

  @override
  void onInit() {
    super.onInit();
    endtime = DateTime(
      now.year,
      now.month,
      now.day + 1,
      now.hour,
      now.minute,
    ).obs;
    if (voteId != null) {
      queryData();
    } else {
      _restoreDraft();
    }
  }

  static const _draftKey = 'create_vote';

  void _restoreDraft() {
    final data = DraftService.load(_draftKey);
    if (data == null) return;
    final draftTitle = data['title'];
    if (draftTitle is String) title.value = draftTitle;
    final draftDesc = data['desc'];
    if (draftDesc is String) desc.value = draftDesc;
    final draftType = data['type'];
    if (draftType is int) type.value = draftType;
    final draftChoice = data['choiceCnt'];
    if (draftChoice is int) choiceCnt.value = draftChoice;
    final draftEnd = data['endTime'];
    if (draftEnd is int && draftEnd > 0) {
      final restored = DateTime.fromMillisecondsSinceEpoch(draftEnd);
      if (restored.isAfter(DateTime.now())) endtime.value = restored;
    }
    final draftOptions = data['options'];
    if (draftOptions is List && draftOptions.length >= 2) {
      final restoredOptions = <Option>[];
      for (final raw in draftOptions) {
        if (raw is Map) {
          restoredOptions.add(
            Option(
              optDesc: raw['desc']?.toString() ?? '',
              imgUrl: raw['img']?.toString() ?? '',
            ),
          );
        }
      }
      if (restoredOptions.length >= 2) options.value = restoredOptions;
    }
    updateCanCreate();
  }

  void _saveDraft() {
    if (voteId != null) return;
    final hasContent = title.value.trim().isNotEmpty ||
        desc.value.trim().isNotEmpty ||
        options.any((e) => (e.optDesc ?? '').trim().isNotEmpty);
    if (!hasContent) {
      DraftService.clear(_draftKey);
      return;
    }
    DraftService.save(_draftKey, {
      'title': title.value,
      'desc': desc.value,
      'type': type.value,
      'choiceCnt': choiceCnt.value,
      'endTime': endtime.value.millisecondsSinceEpoch,
      'options': options
          .map((e) => {'desc': e.optDesc ?? '', 'img': e.imgUrl ?? ''})
          .toList(),
    });
  }

  @override
  void onClose() {
    _saveDraft();
    super.onClose();
  }

  Future<void> queryData() async {
    final res = await DynamicsHttp.voteInfo(voteId);
    if (res case Success(:final response)) {
      key = Utils.generateRandomString(6);
      title.value = response.title!;
      desc.value = response.desc ?? '';
      type.value = response.options.first.imgUrl?.isNotEmpty == true ? 1 : 0;
      options.value = response.options;
      choiceCnt.value = response.choiceCnt!;
      endtime.value = DateTime.fromMillisecondsSinceEpoch(
        response.endTime! * 1000,
      );
      canCreate.value = true;
    } else {
      showConfirmDialog(
        context: Get.context!,
        title: Text(res.toString()),
        onConfirm: Get.back,
      );
    }
  }

  void onDel(int i) {
    options.removeAt(i);
    updateCanCreate();
    if (choiceCnt.value > options.length) {
      choiceCnt.value = options.length;
    }
  }

  Future<void> onCreate() async {
    final voteInfo = VoteInfo(
      title: title.value,
      desc: desc.value,
      type: type.value,
      duration: endtime.value.difference(now).inSeconds,
      options: options,
      onlyFansLevel: 0,
      choiceCnt: choiceCnt.value,
      votePublisher: Accounts.main.mid,
      voteId: voteId,
    );
    final res = await (voteId == null
        ? DynamicsHttp.createVote(voteInfo)
        : DynamicsHttp.updateVote(voteInfo));
    if (res case Success(:final response)) {
      voteInfo.voteId = response;
      DraftService.clear(_draftKey);
      Get.back(result: voteInfo);
    } else {
      res.toast();
    }
  }

  Future<void> onUpload(int index, String path) async {
    final res = await MsgHttp.uploadBfs(
      path: path,
      category: 'daily',
      biz: 'vote',
    );
    if (res case Success(:final response)) {
      options
        ..[index].imgUrl = response.imageUrl
        ..refresh();
      updateCanCreate();
    } else {
      res.toast();
    }
  }
}
