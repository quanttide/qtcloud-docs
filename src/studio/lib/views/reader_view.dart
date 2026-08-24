// 阅读器视图（ReaderView）
//
// Markdown 只读渲染（复用 flutter_markdown_plus——不重复造渲染内核）；
// 底部提供 上一章 / 下一章 导航（章节目录顺序，回调给 Cubit.selectChapter）。
// 模式切换（进入编辑）由外层 AppBar 驱动，本组件保持纯阅读。

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../models/document.dart';
import '../models/document_set.dart';

class ReaderView extends StatelessWidget {
  const ReaderView({
    super.key,
    required this.document,
    this.chapters = const [],
    this.currentDocId,
    this.onSelectChapter,
  });

  /// 当前章节（含正文）
  final Document document;

  /// 章节目录（用于上一章/下一章导航）
  final List<DocumentRef> chapters;

  /// 当前章节 id（定位上一章/下一章）
  final String? currentDocId;

  /// 章节导航回调（null = 不显示导航栏）
  final ValueChanged<String>? onSelectChapter;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int index = chapters.indexWhere(
      (DocumentRef ref) => ref.id == currentDocId,
    );
    final bool hasNav = onSelectChapter != null && chapters.isNotEmpty;
    final DocumentRef? prev = index > 0 ? chapters[index - 1] : null;
    final DocumentRef? next =
        index >= 0 && index < chapters.length - 1 ? chapters[index + 1] : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.title,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  [
                    if (document.type.isNotEmpty) '类型：${document.type}',
                    if (document.status.isNotEmpty) '状态：${document.status}',
                    if (document.path.isNotEmpty) '路径：${document.path}',
                  ].join(' · '),
                  style: textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                const Divider(height: 32),
                if (document.content.isEmpty)
                  Text(
                    '暂无内容（骨架文档，待补充）',
                    style: textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  )
                else
                  Markdown(
                    data: document.content,
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    styleSheet: MarkdownStyleSheet.fromTheme(
                      Theme.of(context),
                    ).copyWith(
                      p: textTheme.bodyLarge?.copyWith(height: 1.6),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (hasNav)
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _NavButton(
                  icon: Icons.chevron_left,
                  label: prev?.title ?? '',
                  enabled: prev != null,
                  onPressed: prev == null
                      ? null
                      : () => onSelectChapter!(prev.id),
                ),
                _NavButton(
                  icon: Icons.chevron_right,
                  label: next?.title ?? '',
                  enabled: next != null,
                  onPressed: next == null
                      ? null
                      : () => onSelectChapter!(next.id),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.label,
    required this.enabled,
    this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 160),
        child: Text(
          enabled ? label : '没有更多章节',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: enabled ? null : scheme.outlineVariant,
          ),
        ),
      ),
    );
  }
}
