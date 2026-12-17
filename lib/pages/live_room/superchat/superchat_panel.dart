import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/models_new/live/live_superchat/item.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart'
    show platformClampingPhysics;
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/models/common/super_chat_type.dart';
import 'package:PiliPlus/pages/live_room/controller.dart';
import 'package:PiliPlus/pages/live_room/superchat/superchat_card.dart';
import 'package:PiliPlus/pages/search/controller.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:material_ui/material_ui.dart';

class SuperChatPanel extends StatefulWidget {
  const SuperChatPanel({
    super.key,
    required this.controller,
  });

  final LiveRoomController controller;

  @override
  State<SuperChatPanel> createState() => _SuperChatPanelState();
}

class _SuperChatPanelState extends DebounceStreamState<SuperChatPanel, bool>
    with AutomaticKeepAliveClientMixin {
  @override
  Duration get duration => const Duration(milliseconds: 300);

  late final persistentSC =
      widget.controller.superChatType == SuperChatType.persist;

  int _filter = 0; // 0 全部 1 进行中 2 历史

  List<SuperChatItem> _filteredList() {
    final controller = widget.controller;
    if (_filter == 2) return controller.superChatHistory;
    if (_filter == 1) {
      return controller.superChatMsg.where((e) => !e.expired).toList();
    }
    return controller.superChatMsg;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: 6,
                    children: [
                      _buildFilterChip(0, '全部'),
                      _buildFilterChip(1, '进行中'),
                      _buildFilterChip(2, '历史'),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: '清空当前超级留言',
                visualDensity: VisualDensity.compact,
                onPressed: widget.controller.superChatMsg.isEmpty
                    ? null
                    : () => showConfirmDialog(
                        context: context,
                        title: const Text('清空超级留言？'),
                        content: const Text('清空后仍可在“历史”中查看已结束的留言。'),
                        onConfirm: widget.controller.clearAllSC,
                      ),
                icon: const Icon(AppIcons.deleteForeverOutlined, size: 20),
              ),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
            final list = _filteredList();
            if (list.isEmpty) {
              return Center(
                child: Text(
                  _filter == 2 ? '暂无历史超级留言' : '暂无超级留言',
                  style: TextStyle(
                    fontSize: AppTextSize.bodyLarge,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            }
            return ListView.separated(
              key: PageStorageKey((_SuperChatPanelState, _filter)),
              padding: const EdgeInsets.symmetric(
                horizontal: AppMetric.pagePaddingCompact,
              ),
              physics: platformClampingPhysics,
              itemCount: list.length,
              findItemIndexCallback: (key) {
                final index = list.indexWhere(
                  (i) => i.id == (key as ValueKey<int>).value,
                );
                return index == -1 ? null : index;
              },
              itemBuilder: (context, index) {
                final item = list[index];
                return SuperChatCard(
                  key: ValueKey(item.id),
                  item: item,
                  onRemove: _filter == 2 ? null : () => ctr?.add(true),
                  persistentSC: persistentSC || _filter == 2,
                  onReport: () => widget.controller.reportSC(item),
                );
              },
              separatorBuilder: (_, _) => const SizedBox(height: 8),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildFilterChip(int value, String label) {
    final theme = Theme.of(context);
    final selected = _filter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      visualDensity: VisualDensity.compact,
      labelStyle: TextStyle(
        fontSize: AppTextSize.body,
        color: selected
            ? theme.colorScheme.onSecondaryContainer
            : theme.colorScheme.onSurfaceVariant,
      ),
      onSelected: (_) => setState(() => _filter = value),
    );
  }

  @override
  void onValueChanged(value) => widget.controller.clearSC();

  @override
  bool get wantKeepAlive => true;
}
