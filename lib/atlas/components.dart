import 'package:PiliPlus/common/app_icons.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/common/design_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:flutter/services.dart' show Clipboard;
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

  Future<void> _paste(BuildContext context) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('剪贴板为空')));
      }
      return;
    }
    controller.text = text;
    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: text.length,
    );
    change(text);
    focus.requestFocus();
  }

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
            style: TextStyle(
              fontSize: 15,
              letterSpacing: 0,
              height: 1.3,
              color: colors.onSurface,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintMaxLines: 1,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              suffixIcon: ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) => value.text.isEmpty
                    ? IconButton(
                        tooltip: '粘贴剪贴板',
                        onPressed: () => _paste(context),
                        icon: const Icon(AppIcons.paste, size: 19),
                      )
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
        const SizedBox(width: 8),
        IconButton(
          tooltip: '搜索',
          onPressed: submit,
          style: IconButton.styleFrom(
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            minimumSize: const Size.square(44),
            shape: const RoundedRectangleBorder(
              borderRadius: Style.buttonRadius,
            ),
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
    this.onCopy,
    this.history = false,
  });
  final Widget title;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onCopy;
  final bool history;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppMetric.pagePadding, 4, 16, 4),
      child: Semantics(
        button: true,
        hint: history ? '长按删除记录' : null,
        child: Material(
          color: Style.cardColor(theme),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppMetric.cardRadius),
            side: BorderSide(
              color: Style.cardBorderColor(c),
              width: AppMetric.cardBorderWidth,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              feedBack();
              onTap();
            },
            onLongPress: onLongPress == null
                ? null
                : () {
                    feedBack();
                    onLongPress!();
                  },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 50),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: history
                            ? c.surfaceContainerHigh
                            : c.primary.withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        history ? AppIcons.history : AppIcons.search,
                        size: 18,
                        color: history ? c.onSurfaceVariant : c.primary,
                      ),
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
                    const SizedBox(width: 8),
                    if (onCopy != null)
                      IconButton(
                        tooltip: '复制关键词',
                        onPressed: onCopy,
                        constraints: const BoxConstraints.tightFor(
                          width: AppMetric.touchTarget,
                          height: AppMetric.touchTarget,
                        ),
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          AppIcons.copy,
                          size: 17,
                          color: c.onSurfaceVariant,
                        ),
                      )
                    else
                      Icon(
                        AppIcons.northWest,
                        size: 16,
                        color: c.onSurfaceVariant.withValues(alpha: .55),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
