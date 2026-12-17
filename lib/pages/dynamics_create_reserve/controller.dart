import 'package:PiliPlus/http/dynamics.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models_new/dynamic/dyn_reserve_info/data.dart';
import 'package:PiliPlus/services/draft_service.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:get/get.dart';

class CreateReserveController extends GetxController {
  CreateReserveController(this.sid);
  final int? sid;
  final RxInt subType = 0.obs;
  String key = Utils.generateRandomString(6);
  final RxString title = ''.obs;
  final now = DateTime.now();
  late final Rx<DateTime> date;
  late final end = now.copyWith(day: now.day + 90);
  final RxBool canCreate = false.obs;

  @override
  void onInit() {
    super.onInit();
    date = DateTime(now.year, now.month, now.day + 1, 20, 0).obs;
    if (sid != null) {
      queryData();
    } else {
      _restoreDraft();
    }
  }

  static const _draftKey = 'create_reserve';

  void _restoreDraft() {
    final data = DraftService.load(_draftKey);
    if (data == null) return;
    final draftTitle = data['title'];
    if (draftTitle is String) title.value = draftTitle;
    final draftType = data['subType'];
    if (draftType is int) subType.value = draftType;
    final draftTime = data['date'];
    if (draftTime is int && draftTime > 0) {
      final restored = DateTime.fromMillisecondsSinceEpoch(draftTime);
      if (restored.isAfter(DateTime.now())) date.value = restored;
    }
    updateCanCreate();
  }

  void _saveDraft() {
    if (sid != null) return;
    if (title.value.trim().isEmpty) {
      DraftService.clear(_draftKey);
      return;
    }
    DraftService.save(_draftKey, {
      'title': title.value,
      'subType': subType.value,
      'date': date.value.millisecondsSinceEpoch,
    });
  }

  @override
  void onClose() {
    _saveDraft();
    super.onClose();
  }

  void updateCanCreate() {
    canCreate.value = title.value.trim().isNotEmpty;
  }

  Future<void> queryData() async {
    final res = await DynamicsHttp.reserveInfo(sid: sid);
    if (res case Success(:final response)) {
      key = Utils.generateRandomString(6);
      title.value = response.title!;
      date.value = DateTime.fromMillisecondsSinceEpoch(
        response.livePlanStartTime! * 1000,
      );
      canCreate.value = true;
    } else {
      res.toast();
    }
  }

  Future<void> onCreate() async {
    final livePlanStartTime = date.value.millisecondsSinceEpoch ~/ 1000;
    final res = sid == null
        ? await DynamicsHttp.createReserve(
            title: title.value,
            subType: subType.value,
            livePlanStartTime: livePlanStartTime,
          )
        : await DynamicsHttp.updateReserve(
            sid: sid!,
            subType: subType.value,
            title: title.value,
            livePlanStartTime: livePlanStartTime,
          );
    if (res case Success(:final response)) {
      DraftService.clear(_draftKey);
      Get.back(
        result: ReserveInfoData(
          id: response,
          title: title.value,
          livePlanStartTime: livePlanStartTime,
        ),
      );
    } else {
      res.toast();
    }
  }
}
