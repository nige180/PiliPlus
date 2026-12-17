import 'dart:async';
import 'dart:io';
import 'dart:math' show max;

import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/models/common/publish_panel_type.dart';
import 'package:PiliPlus/services/draft_service.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:chat_bottom_container/chat_bottom_container.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

abstract class CommonPublishPage<T> extends StatefulWidget {
  const CommonPublishPage({
    super.key,
    this.initialValue,
    this.imageLengthLimit = 9,
    this.onSave,
    this.autofocus = true,
    this.panelType = .none,
  });

  final String? initialValue;
  final int imageLengthLimit;
  final ValueChanged<T>? onSave;
  final bool autofocus;
  final PanelType panelType;
}

abstract class CommonPublishPageState<T extends CommonPublishPage>
    extends State<T>
    with WidgetsBindingObserver {
  late bool _paused = false;
  late final FocusNode focusNode;
  late final ChatBottomPanelContainerController<PanelType> controller;
  TextEditingController get editController;

  late final Rx<PanelType> panelType;
  late final RxBool enablePublish = false.obs;

  bool isPublishing = false;

  bool hasPub = false;
  late String _initialDraftText;
  String get initialDraftText => _initialDraftText;
  bool _allowPopOnce = false;
  void initPubState();

  bool get handleKeyboard => Platform.isAndroid && widget.autofocus;

  late ThemeData theme;

  @override
  void initState() {
    super.initState();
    final panelType = widget.panelType;
    this.panelType = Rx(panelType);
    controller = ChatBottomPanelContainerController<PanelType>(
      data: panelType,
      uiScale: Pref.uiScale,
      currentPanelType: panelType == .none ? .none : .other,
    );

    focusNode = FocusNode();

    if (handleKeyboard) {
      WidgetsBinding.instance.addObserver(this);
    }

    initPubState();
    _initialDraftText = editController.text.trim();

    // 草稿恢复放到首帧之后，确保子类自己的控制器（标题、话题等）已初始化。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || hasPub) return;
      final data = DraftService.load(draftKey);
      if (data == null || data.isEmpty) return;
      restoreDraft(data);
      _initialDraftText = editController.text.trim();
      if (editController.text.trim().isNotEmpty || hasDraftExtra) {
        enablePublish.value = true;
      }
      if (mounted) setState(() {});
    });

    if (widget.autofocus) {
      _requestFocus(duration: const Duration(milliseconds: 300));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    initTheme();
  }

  void initTheme() {
    theme = Theme.of(context);
  }

  @override
  void dispose() {
    if (!hasPub) {
      _saveDraft();
      onSave();
    } else {
      DraftService.clear(draftKey);
    }
    focusNode.dispose();
    editController.dispose();
    if (handleKeyboard) {
      WidgetsBinding.instance.removeObserver(this);
    }
    super.dispose();
  }

  /// 草稿存储键：不同面板/不同编辑对象互相隔离。
  String get draftKey =>
      '${runtimeType}_${widget.initialValue?.hashCode ?? ''}';

  bool get hasDraftExtra => false;

  Map<String, dynamic> collectDraftExtra() => const {};

  void restoreDraft(Map<String, dynamic> data) {
    final text = data['text'];
    if (text is String && text.isNotEmpty && editController.text.trim().isEmpty) {
      editController.text = text;
      enablePublish.value = true;
    }
  }

  void _saveDraft() {
    final text = editController.text;
    final extra = collectDraftExtra();
    if (text.trim().isEmpty && extra.isEmpty) {
      DraftService.clear(draftKey);
      return;
    }
    DraftService.save(draftKey, {'text': text, ...extra});
  }

  void _safeRequestFocus() {
    if (mounted) {
      focusNode.requestFocus();
    }
  }

  void _requestFocus({Duration duration = const Duration(microseconds: 200)}) {
    Timer(duration, _safeRequestFocus);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == .resumed) {
      if (_paused) {
        _paused = false;
        final panelType = this.panelType.value;
        if (panelType == .keyboard || panelType == .none) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (focusNode.hasFocus) {
              focusNode.unfocus();
              _requestFocus();
            } else {
              _requestFocus();
            }
          });
        }
      }
    } else if (state == .paused) {
      _paused = true;
      if (focusNode.hasFocus) {
        focusNode.unfocus();
      }
    }
  }

  void updatePanelType(PanelType type) {
    controller.updatePanelType(
      type == .keyboard ? .keyboard : .other,
      data: type,
    );
  }

  void hidePanel([_]) {
    if (focusNode.hasFocus) focusNode.unfocus();
    if (ChatBottomPanelType.none == controller.currentPanelType) return;
    controller.updatePanelType(ChatBottomPanelType.none);
  }

  Widget buildEmojiPickerPanel() {
    double height = MediaQuery.isTabletOf(context) ? 300 : 170;
    final keyboardHeight = controller.keyboardHeight;
    if (keyboardHeight != 0) {
      height = max(height, keyboardHeight);
    }
    return SizedBox(
      height: height,
      child: customPanel,
    );
  }

  Widget buildMorePanel() => const SizedBox.shrink();

  Widget _buildPanel(PanelType? type) {
    if (type == null) return const SizedBox.shrink();
    switch (type) {
      case .emoji:
        return buildEmojiPickerPanel();
      case .more:
        return buildMorePanel();
      default:
        return const SizedBox.shrink();
    }
  }

  void _onPanelTypeChange(ChatBottomPanelType panelType, PanelType? data) {
    switch (panelType) {
      case .none:
        this.panelType.value = .none;
      case .keyboard:
        this.panelType.value = .keyboard;
      case .other:
        if (data == null) return;
        this.panelType.value = data;
    }
  }

  Widget buildPanelContainer([Color? panelBgColor]) {
    return ChatBottomPanelContainer<PanelType>(
      controller: controller,
      inputFocusNode: focusNode,
      otherPanelWidget: _buildPanel,
      onPanelTypeChange: _onPanelTypeChange,
      panelBgColor: panelBgColor ?? theme.colorScheme.surface,
    );
  }

  void onSubmitted(String value) {
    if (enablePublish.value) {
      onPublishThrottle();
    }
  }

  void onPublishThrottle() {
    if (isPublishing) return;
    isPublishing = true;
    onPublish().whenComplete(() => isPublishing = false);
  }

  Future<void> onPublish();

  Future<void> onCustomPublish({List? pictures});

  Widget? get customPanel => null;

  void onChanged(String value) {
    enablePublish.value = value.trim().isNotEmpty;
  }

  void onSave();

  /// 是否存在尚未发布、且与初始内容不同的草稿。
  bool get hasUnsavedDraft {
    if (hasPub) return false;
    final current = editController.text.trim();
    return current != _initialDraftText &&
        (enablePublish.value || current.isNotEmpty);
  }

  /// 为发布/回复面板统一加上返回确认，避免误触返回丢失输入。
  Widget guardUnsavedLeave(Widget child) {
    return PopScope(
      canPop: _allowPopOnce || !hasUnsavedDraft,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || !hasUnsavedDraft) return;
        final leave = await showConfirmDialog(
          context: context,
          title: const Text('放弃编辑？'),
          content: const Text('当前内容尚未发布，退出后将自动保存草稿。'),
        );
        if (leave && mounted) {
          setState(() => _allowPopOnce = true);
          Navigator.of(context).pop();
        }
      },
      child: child,
    );
  }
}
