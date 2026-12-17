part of 'package:PiliPlus/pages/live_room/controller.dart';

mixin _LiveSCMixin on GetxController, _LiveDataMixin {
  late final fsSC = Rxn<SuperChatItem>();
  late final enableFSSC = Pref.enableFullScreenSC;
  late final fsSCScale = Pref.fullScreenSCScale;
  late final fsSCOpacity = Pref.fullScreenSCOpacity;

  final superChatType = Pref.superChatType;
  late final showSuperChat = superChatType != SuperChatType.disable;
  late final RxList<SuperChatItem> superChatMsg = <SuperChatItem>[].obs;
  final RxList<SuperChatItem> superChatHistory = <SuperChatItem>[].obs;

  String get _historyKey => 'live_sc_history_$roomId';

  late final RxInt pageIndex = 0.obs;
  PageController? pageController;

  @override
  void onInit() {
    if (showSuperChat) {
      pageController = PageController();
      _loadHistory();
    }
    super.onInit();
  }

  void _loadHistory() {
    try {
      final raw = GStorage.localCache.get(_historyKey);
      if (raw is String && raw.isNotEmpty) {
        final list = jsonDecode(raw);
        if (list is List) {
          superChatHistory.assignAll(
            list
                .whereType<Map>()
                .map(
                  (e) => SuperChatItem.fromJson(
                    Map<String, dynamic>.from(e),
                    roomId,
                  ),
                ),
          );
        }
      }
    } catch (_) {}
  }

  void _saveHistory() {
    try {
      GStorage.localCache.put(
        _historyKey,
        jsonEncode(superChatHistory.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  void _archiveSC(Iterable<SuperChatItem> items) {
    var changed = false;
    for (final item in items) {
      if (superChatHistory.any((e) => e.id == item.id)) continue;
      superChatHistory.insert(0, item);
      changed = true;
    }
    if (!changed) return;
    while (superChatHistory.length > 100) {
      superChatHistory.removeLast();
    }
    _saveHistory();
  }

  void clearAllSC() {
    if (superChatMsg.isNotEmpty) {
      _archiveSC(superChatMsg.toList());
      superChatMsg.clear();
    }
    if (enableFSSC) fsSC.value = null;
  }

  void clearSuperChatHistory() {
    superChatHistory.clear();
    _saveHistory();
  }

  Future<void> getSuperChatMsg() async {
    final res = await LiveHttp.superChatMsg(roomId);
    if (isClosed) return;
    if (res.dataOrNull?.list case final list? when list.isNotEmpty) {
      superChatMsg.addAll(list);
    }
  }

  void clearSC() {
    final expired = superChatMsg.where((e) => e.expired).toList();
    if (expired.isNotEmpty) {
      _archiveSC(expired);
      superChatMsg.removeWhere((e) => e.expired);
    }
  }

  @override
  void onClose() {
    pageController?.dispose();
    pageController = null;
    if (showSuperChat) {
      superChatMsg.clear();
      if (enableFSSC) fsSC.value = null;
    }
    super.onClose();
  }
}
