// 仓储单元测试：内存实现（测试注入）——加载 / 保存生效

import 'package:flutter_test/flutter_test.dart';

import 'package:studio/models/document.dart';
import 'package:studio/models/document_set.dart';
import 'package:studio/repositories/document_repository.dart';

import '../helpers/fixtures.dart';

void main() {
  group('InMemoryDocumentRepository', () {
    test('loadDocumentSets 按状态成熟度降序', () async {
      final InMemoryDocumentRepository repo = InMemoryDocumentRepository(
        docsets: sortedDocsetSamples(),
      );
      final List<DocumentSet> docsets = await repo.loadDocumentSets();
      expect(
        docsets.map((DocumentSet ds) => ds.id).toList(),
        ['published', 'ready', 'wip', 'skeleton'],
      );
    });

    test('loadDocumentSet 返回含章节目录的文档集', () async {
      final InMemoryDocumentRepository repo = handbookRepository();
      final DocumentSet docset = await repo.loadDocumentSet('handbook');
      expect(docset.title, 'studio 客户端手册');
      expect(docset.chapters, hasLength(2));
      expect(docset.chapters.first.id, 'c1');
    });

    test('loadDocumentSet 未知 id 抛异常', () async {
      final InMemoryDocumentRepository repo = handbookRepository();
      expect(
        () => repo.loadDocumentSet('nope'),
        throwsA(isA<DocumentRepositoryException>()),
      );
    });

    test('loadDocument 返回章节正文', () async {
      final InMemoryDocumentRepository repo = handbookRepository();
      final Document document = await repo.loadDocument('handbook', 'c2');
      expect(document.title, '第二章 运行与构建');
      expect(document.content, contains('运行内容'));
    });

    test('loadDocument 未知文档抛异常', () async {
      final InMemoryDocumentRepository repo = handbookRepository();
      expect(
        () => repo.loadDocument('handbook', 'nope'),
        throwsA(isA<DocumentRepositoryException>()),
      );
    });

    test('saveDocument 持久化生效——再次加载取到新内容', () async {
      final InMemoryDocumentRepository repo = handbookRepository();
      final Document original = await repo.loadDocument('handbook', 'c1');
      final Document updated = original.copyWith(
        content: '# 修改后的内容',
        status: '可发布',
      );
      await repo.saveDocument(updated);

      final Document reloaded = await repo.loadDocument('handbook', 'c1');
      expect(reloaded.content, '# 修改后的内容');
      expect(reloaded.status, '可发布');
      // 不影响其他章节
      final Document c2 = await repo.loadDocument('handbook', 'c2');
      expect(c2.content, contains('运行内容'));
    });

    test('loadDocumentSets 空列表', () async {
      final InMemoryDocumentRepository repo = InMemoryDocumentRepository();
      expect(await repo.loadDocumentSets(), isEmpty);
    });
  });
}
