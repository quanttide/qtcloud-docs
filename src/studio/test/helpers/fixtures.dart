// 测试夹具：样例文档集 / 文档 / 内存仓储

import 'package:studio/models/document.dart';
import 'package:studio/models/document_set.dart';
import 'package:studio/repositories/document_repository.dart';

/// 手册文档集：两章（用于 TOC 导航 / 章节切换测试）。
DocumentSet handbookDocset() {
  return const DocumentSet(
    id: 'handbook',
    title: 'studio 客户端手册',
    type: '手册',
    status: '骨架',
    chapters: [
      DocumentRef(id: 'c1', title: '第一章 概述', status: '骨架', order: 1),
      DocumentRef(id: 'c2', title: '第二章 运行与构建', status: '骨架', order: 2),
    ],
  );
}

Document chapter1() {
  return const Document(
    id: 'c1',
    name: 'c1',
    title: '第一章 概述',
    type: '手册',
    status: '骨架',
    content: '# 第一章\n\n概述内容。',
    path: 'c1.md',
    docsetId: 'handbook',
    order: 1,
  );
}

Document chapter2() {
  return const Document(
    id: 'c2',
    name: 'c2',
    title: '第二章 运行与构建',
    type: '手册',
    status: '骨架',
    content: '# 第二章\n\n运行内容。',
    path: 'c2.md',
    docsetId: 'handbook',
    order: 2,
  );
}

/// 三种状态的文档集（用于列表排序测试）。
List<DocumentSet> sortedDocsetSamples() {
  return const [
    DocumentSet(id: 'skeleton', title: '骨架集', type: '手册', status: '骨架'),
    DocumentSet(
      id: 'published',
      title: '已上线集',
      type: '章程',
      status: '已上线',
    ),
    DocumentSet(id: 'ready', title: '可发布集', type: '手册', status: '可发布'),
    DocumentSet(id: 'wip', title: '待完善集', type: '教程', status: '待完善'),
  ];
}

/// 内存仓储：手册文档集（两章）。
InMemoryDocumentRepository handbookRepository() {
  return InMemoryDocumentRepository(
    docsets: [handbookDocset()],
    documents: [chapter1(), chapter2()],
  );
}
