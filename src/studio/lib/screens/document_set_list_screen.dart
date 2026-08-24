// 文档集列表页（DocumentSetListScreen）
//
// 首页——文档集网格卡片（GridView，书的感觉），一眼看到全部文档集与成熟度。
// 布局：SliverGridDelegateWithMaxCrossAxisExtent——手机 2 列 / 平板 3 列 / 桌面 4 列自适应；
// 卡片：首字图标 + title + type 徽标 + status 徽标（骨架灰 / 待完善橙 / 可发布蓝 / 已上线绿）。
// 交互：点击卡片 → 跳转 DocumentSetScreen(id)；下拉刷新重新 load。
// 数据：DocumentSetListCubit（main.dart 注入仓储）→ Repository.loadDocumentSets()。

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/document_set.dart';
import '../repositories/document_repository.dart';
import '../states/document_set_list_cubit.dart';
import 'document_set_screen.dart';

class DocumentSetListScreen extends StatelessWidget {
  const DocumentSetListScreen({super.key, required this.repository});

  /// 文档仓储（注入 DocumentSetScreen 时透传）
  final DocumentRepository repository;

  void _open(BuildContext context, DocumentSet docset) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DocumentSetScreen(
          docsetId: docset.id,
          repository: repository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DocumentSetListCubit>();
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book_outlined),
            SizedBox(width: 8),
            Text('文档管理器'),
          ],
        ),
      ),
      body: BlocBuilder<DocumentSetListCubit, DocumentSetListState>(
        builder: (context, state) {
          if (state.loading && state.docsets.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.hasError && state.docsets.isEmpty) {
            return _ErrorView(
              message: state.error!,
              onRetry: cubit.load,
            );
          }
          if (state.docsets.isEmpty) {
            return const _EmptyView();
          }
          return RefreshIndicator(
            onRefresh: cubit.load,
            child: GridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 280,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 148,
              ),
              itemCount: state.docsets.length,
              itemBuilder: (context, index) {
                final DocumentSet docset = state.docsets[index];
                return _DocSetCard(
                  docset: docset,
                  onTap: () => _open(context, docset),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// 文档集卡片：首字图标 + title + type / status 徽标。
class _DocSetCard extends StatelessWidget {
  const _DocSetCard({required this.docset, required this.onTap});

  final DocumentSet docset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: scheme.primaryContainer,
                child: Text(
                  docset.title.isEmpty ? '?' : docset.title.characters.first,
                  style: textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                docset.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (docset.type.isNotEmpty)
                    _Badge(
                      label: docset.type,
                      color: scheme.secondary,
                      filled: false,
                    ),
                  if (docset.status.isNotEmpty)
                    _Badge(label: docset.status, color: _statusColor(scheme, docset.status)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 状态颜色映射（骨架→待完善→可发布→已上线）。
Color _statusColor(ColorScheme scheme, String status) {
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

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color, this.filled = true});

  final String label;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: filled ? color.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// 空状态：暂无文档集。
class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            '暂无文档集',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ],
      ),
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
