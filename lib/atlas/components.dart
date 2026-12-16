import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/common/app_surfaces.dart';
import 'package:material_ui/material_ui.dart';

class AtlasQuery extends StatelessWidget {
  const AtlasQuery({
    super.key,
    required this.controller,
    required this.focus,
    required this.hint,
    required this.change,
    required this.submit,
    required this.clear,
  });
  final TextEditingController controller;
  final FocusNode focus;
  final String hint;
  final ValueChanged<String> change;
  final VoidCallback submit, clear;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: TextField(
            autofocus: true,
            controller: controller,
            focusNode: focus,
            onChanged: change,
            onSubmitted: (_) => submit(),
            textInputAction: TextInputAction.search,
            maxLines: 1,
            textAlignVertical: TextAlignVertical.center,
            style: const TextStyle(fontSize: 15, letterSpacing: 0, height: 1.3),
            decoration: InputDecoration(
              hintText: hint,
              hintMaxLines: 1,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              suffixIcon: ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) => value.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: '清空',
                        onPressed: () {
                          clear();
                          focus.requestFocus();
                        },
                        icon: const Icon(AppIcons.close, size: 20),
                      ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: '搜索',
          onPressed: submit,
          style: IconButton.styleFrom(
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            minimumSize: const Size.square(42),
          ),
          icon: const Icon(AppIcons.search, size: 22),
        ),
      ],
    );
  }
}

class AtlasResultRow extends StatelessWidget {
  const AtlasResultRow({
    super.key,
    required this.title,
    required this.onTap,
    this.onLongPress,
    this.history = false,
  });
  final Widget title;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool history;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Material(
      color: context.surfaces.page,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Icon(
                  history ? AppIcons.history : AppIcons.search,
                  size: 20,
                  color: c.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DefaultTextStyle(
                    style: TextStyle(
                      fontSize: 15,
                      letterSpacing: 0,
                      height: 1.4,
                      color: c.onSurface,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    child: title,
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.north_west_rounded,
                  size: 16,
                  color: c.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
