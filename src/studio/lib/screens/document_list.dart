// 文档管理页面（文档管理器）
//
// 文档清单：从本地内置数据源（assets/data/*.json）加载，前后端解耦、离线可用；
// 展示文档类型与生命周期状态，点击从右侧弹窗显示详情。
// （服务端 API 代码保留于 services/document_api.dart，未来恢复时切换注入）

import 'package:flutter/material.dart';

import '../models/document.dart';
import '../services/document_store.dart';
import 'document_detail.dart';

class DocumentScreen extends StatefulWidget {
  const DocumentScreen({super.key, this.store});

  /// 文档数据源（测试可注入替身，默认本地标本）
  final DocumentStore? store;

  @override
  State<DocumentScreen> createState() => _DocumentScreenState();
}

class _DocumentScreenState extends State<DocumentScreen> {
  late final DocumentStore _store =
      widget.store ?? const AssetDocumentStore();
  late Future<List<Document>> _future = _store.fetchDocuments();

  void _reload() {
    setState(() {
      _future = _store.fetchDocuments();
    });
  }

  /// 点击列表项，从右侧弹窗显示文档详情
  void _showDetail(BuildContext context, Document document) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '文档详情',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.centerRight,
          child: Material(
            elevation: 8,
            child: SizedBox(
              width: 480,
              height: double.infinity,
              child: DocumentDetailScreen(document: document),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: animation.drive(
            Tween(begin: const Offset(1, 0), end: Offset.zero),
          ),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('文档管理器')),
      body: FutureBuilder<List<Document>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _ErrorView(
              message: snapshot.error.toString(),
              onRetry: _reload,
            );
          }
          final List<Document> documents = snapshot.data ?? [];
          if (documents.isEmpty) {
            return const Center(child: Text('暂无文档'));
          }
          return RefreshIndicator(
            onRefresh: () async {
              final Future<List<Document>> future = _store.fetchDocuments();
              setState(() {
                _future = future;
              });
              await future;
            },
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: documents.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final Document document = documents[index];
                return ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(document.title),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (document.type.isNotEmpty)
                          _Chip(
                            label: document.type,
                            color: Theme.of(
                              context,
                            ).colorScheme.secondary,
                          ),
                        if (document.status.isNotEmpty)
                          _Chip(
                            label: document.status,
                            color: _statusColor(
                              Theme.of(context).colorScheme,
                              document.status,
                            ),
                          ),
                        Text(
                          document.name,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showDetail(context, document),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// 状态 Chip 颜色映射（骨架→待完善→可发布→已上线）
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

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      labelStyle: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      side: BorderSide(color: color.withValues(alpha: 0.4)),
    );
  }
}

/// 加载失败视图：错误信息 + 重试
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
            const Text('加载文档失败'),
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
