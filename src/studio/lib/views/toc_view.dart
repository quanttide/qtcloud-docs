// 章节目录视图（TocView）
//
// 形态：桌面左栏固定 / 手机抽屉（点击展开）——同一组件，由外层决定承载。
// 输入：章节目录（DocumentRef）+ 当前章节；点击回调给 Cubit（selectChapter）。

import 'package:flutter/material.dart';

import '../models/document_set.dart';

class TocView extends StatelessWidget {
  const TocView({
    super.key,
    required this.chapters,
    this.currentDocId,
    required this.onSelect,
    this.title,
  });

  /// 章节目录（按 order 有序）
  final List<DocumentRef> chapters;

  /// 当前章节 id（高亮）
  final String? currentDocId;

  /// 章节点击回调（selectChapter）
  final ValueChanged<String> onSelect;

  /// 可选标题（抽屉模式显示文档集名）
  final String? title;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              title!,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.zero,
            itemCount: chapters.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final DocumentRef ref = chapters[index];
              final bool selected = ref.id == currentDocId;
              return ListTile(
                selected: selected,
                selectedTileColor: scheme.secondaryContainer.withValues(
                  alpha: 0.4,
                ),
                dense: true,
                leading: Text(
                  '${ref.order}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected
                        ? scheme.primary
                        : scheme.outline,
                  ),
                ),
                title: Text(
                  ref.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                subtitle: ref.status.isEmpty
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _StatusBadge(
                            status: ref.status,
                            compact: true,
                          ),
                        ),
                      ),
                onTap: () => onSelect(ref.id),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// 状态徽标：骨架灰 / 待完善橙 / 可发布蓝 / 已上线绿（与文档状态机一致）。
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, this.compact = false});

  final String status;
  final bool compact;

  Color _color(ColorScheme scheme) {
    switch (status) {
      case '已上线':
        return Colors.green;
      case '可发布':
        return Colors.blue;
      case '待完善':
        return Colors.orange;
      default:
        return scheme.outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color color = _color(scheme);
    return Container(
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 6, vertical: 1)
          : const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        status,
        style: (compact
                ? Theme.of(context).textTheme.labelSmall
                : Theme.of(context).textTheme.labelMedium)
            ?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
