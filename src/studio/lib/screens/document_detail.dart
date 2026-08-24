// 文档详情页面
//
// 展示文档的完整内容（content，Markdown 渲染），由文档列表右侧弹窗打开。
// 同时展示类型、状态、路径等元信息。

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../models/document.dart';

class DocumentDetailScreen extends StatelessWidget {
  const DocumentDetailScreen({super.key, required this.document});

  final Document document;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('文档详情'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(document.title, style: textTheme.headlineSmall),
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
                ).copyWith(p: textTheme.bodyLarge?.copyWith(height: 1.6)),
              ),
          ],
        ),
      ),
    );
  }
}
