// 编辑器视图（EditorView）
//
// Markdown 编辑（TextField，等宽字体；生产环境保存/取消按钮在外层 AppBar，
// 本组件可选暴露 onSave/onCancel 供独立使用与测试）。
// 输入：Document（初始内容）+ onChanged（草稿更新回调给 Cubit）。

import 'package:flutter/material.dart';

import '../models/document.dart';

class EditorView extends StatefulWidget {
  const EditorView({
    super.key,
    required this.document,
    required this.onChanged,
    this.onSave,
    this.onCancel,
    this.isSaving = false,
  });

  /// 当前章节（初始内容种子）
  final Document document;

  /// 内容变更回调（Cubit.updateContent）
  final ValueChanged<String> onChanged;

  /// 保存回调（可选——生产由 AppBar 承担）
  final VoidCallback? onSave;

  /// 取消回调（可选——生产由 AppBar 承担）
  final VoidCallback? onCancel;

  /// 保存中（禁用输入与操作）
  final bool isSaving;

  @override
  State<EditorView> createState() => _EditorViewState();
}

class _EditorViewState extends State<EditorView> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.document.content);
  }

  @override
  void didUpdateWidget(covariant EditorView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 章节切换（id 变化）→ 重新种子（阅读器重进编辑）。
    if (widget.document.id != oldWidget.document.id) {
      _controller.text = widget.document.content;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool hasActions = widget.onSave != null || widget.onCancel != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            enabled: !widget.isSaving,
            maxLines: null,
            expands: true,
            textAlignVertical: TextAlignVertical.top,
            style: textTheme.bodyMedium?.copyWith(
              fontFamily: 'monospace',
              height: 1.6,
            ),
            decoration: const InputDecoration(
              hintText: '输入 Markdown 内容…',
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
            onChanged: widget.onChanged,
          ),
        ),
        if (hasActions)
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (widget.onCancel != null)
                  TextButton(
                    onPressed: widget.isSaving ? null : widget.onCancel,
                    child: const Text('取消'),
                  ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: widget.isSaving ? null : widget.onSave,
                  child: widget.isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('保存'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
