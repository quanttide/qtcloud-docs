// 文档集页（DocumentSetScreen）——单页分栏：章节目录 + 内容
//
// 用户旅程第二步：点击文档集进入。章节目录 + 内容同页：
// - 桌面（宽度 ≥ 900）：左栏 TocView（固定宽）+ 右栏内容（ReaderView / EditorView 按模式）
// - 手机：TOC 折叠为抽屉（AppBar 汉堡按钮展开）→ 内容区
// AppBar：文档集标题 + 模式切换按钮（编辑 / 保存 / 取消）——由 DocumentSetCubit 驱动。
//
// 依赖 DocumentSetCubit（本页创建，load(docsetId) → 自动选中第一章进入阅读器）。

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/document.dart';
import '../models/document_set.dart';
import '../repositories/document_repository.dart';
import '../states/document_set_cubit.dart';
import '../views/editor_view.dart';
import '../views/reader_view.dart';
import '../views/toc_view.dart';

/// 分栏断点：≥900 视为桌面（左 TOC + 右内容），否则手机（TOC 抽屉）。
const double _desktopBreakpoint = 900;

class DocumentSetScreen extends StatefulWidget {
  const DocumentSetScreen({
    super.key,
    required this.docsetId,
    required this.repository,
  });

  final String docsetId;

  /// 文档仓储（注入 DocumentSetCubit）
  final DocumentRepository repository;

  @override
  State<DocumentSetScreen> createState() => _DocumentSetScreenState();
}

class _DocumentSetScreenState extends State<DocumentSetScreen> {
  late final DocumentSetCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = DocumentSetCubit(widget.repository)..load(widget.docsetId);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<DocumentSetCubit, DocumentSetState>(
        listenWhen: (previous, current) =>
            previous.error != current.error && current.error != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.error!)));
        },
        child: BlocBuilder<DocumentSetCubit, DocumentSetState>(
          builder: (context, state) {
            final DocumentSet? docset = state.docset;
            if (docset == null) {
              if (state.error != null) {
                return Scaffold(
                  appBar: AppBar(title: const Text('文档集')),
                  body: _ErrorView(
                    message: state.error!,
                    onRetry: () => _cubit.load(widget.docsetId),
                  ),
                );
              }
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                final bool desktop =
                    constraints.maxWidth >= _desktopBreakpoint;
                final bool isEditing = state.mode == DocumentSetMode.editing;
                return Scaffold(
                  appBar: AppBar(
                    title: Text(docset.title),
                    actions: [
                      if (!isEditing)
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          tooltip: '编辑',
                          onPressed: state.currentChapter == null
                              ? null
                              : _cubit.enterEdit,
                        )
                      else ...[
                        TextButton(
                          onPressed: state.isSaving ? null : _cubit.exitEdit,
                          child: const Text('取消'),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilledButton(
                            onPressed: state.isSaving ? null : _cubit.save,
                            child: state.isSaving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('保存'),
                          ),
                        ),
                      ],
                    ],
                  ),
                  drawer: desktop
                      ? null
                      : Drawer(
                          child: SafeArea(
                            child: TocView(
                              title: docset.title,
                              chapters: state.chapters,
                              currentDocId: state.currentChapter?.id,
                              onSelect: (String docId) {
                                Navigator.of(context).pop(); // 收起抽屉
                                _cubit.selectChapter(docId);
                              },
                            ),
                          ),
                        ),
                  body: desktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              width: 280,
                              child: Material(
                                color: Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerLow,
                                child: TocView(
                                  title: docset.title,
                                  chapters: state.chapters,
                                  currentDocId: state.currentChapter?.id,
                                  onSelect: _cubit.selectChapter,
                                ),
                              ),
                            ),
                            const VerticalDivider(width: 1),
                            Expanded(child: _buildContent(context, state)),
                          ],
                        )
                      : _buildContent(context, state),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, DocumentSetState state) {
    final Document? chapter = state.currentChapter;
    if (chapter == null) {
      return Center(
        child: Text(
          state.chapters.isEmpty ? '暂无章节' : '请选择章节',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
      );
    }
    if (state.mode == DocumentSetMode.editing) {
      return EditorView(
        document: chapter,
        isSaving: state.isSaving,
        onChanged: _cubit.updateContent,
      );
    }
    return ReaderView(
      document: chapter,
      chapters: state.chapters,
      currentDocId: chapter.id,
      onSelectChapter: _cubit.selectChapter,
    );
  }
}

/// 加载失败视图：错误信息 + 重试。
class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            const Text('加载文档集失败'),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(onPressed: onRetry, child: const Text('重试')),
          ],
        ),
      ),
    );
  }
}
