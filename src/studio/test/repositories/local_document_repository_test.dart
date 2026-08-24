// 本地仓储单元测试：种子标本（assets）+ 本地持久化覆盖层（shared_preferences）
//
// 依赖真实内置标本（pubspec assets 声明），验证：
// - 文档集 / 文档从种子加载；
// - saveDocument 原子写覆盖层 → 再次加载取新内容（含章节目录状态合并）。

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:studio/models/document.dart';
import 'package:studio/models/document_set.dart';
import 'package:studio/repositories/document_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LocalDocumentRepository（种子 + 覆盖层）', () {
    test('loadDocumentSets 从内置标本加载并按状态降序', () async {
      const LocalDocumentRepository repo = LocalDocumentRepository();
      final List<DocumentSet> docsets = await repo.loadDocumentSets();
      expect(docsets, isNotEmpty);
      // 已上线 > 可发布 > 待完善 > 骨架：种子含 可发布/待完善/骨架
      final List<String> ids = docsets
          .map((DocumentSet ds) => ds.id)
          .toList();
      expect(ids, containsAll(['platform-intention', 'feishu-pull', 'studio-handbook']));
      expect(docsets.first.status, '可发布');
    });

    test('loadDocumentSet 返回含章节目录的文档集', () async {
      const LocalDocumentRepository repo = LocalDocumentRepository();
      final DocumentSet docset = await repo.loadDocumentSet('studio-handbook');
      expect(docset.title, 'studio 客户端手册');
      expect(docset.chapters, hasLength(2));
      expect(docset.chapters.first.id, 'studio-overview');
      expect(docset.chapters.first.order, 1);
      expect(docset.chapters.last.id, 'studio-guide');
    });

    test('loadDocumentSet 未知 id 抛异常', () async {
      const LocalDocumentRepository repo = LocalDocumentRepository();
      expect(
        () => repo.loadDocumentSet('nope'),
        throwsA(isA<DocumentRepositoryException>()),
      );
    });

    test('loadDocument 从种子取章节正文', () async {
      const LocalDocumentRepository repo = LocalDocumentRepository();
      final Document document = await repo.loadDocument(
        'studio-handbook',
        'studio-overview',
      );
      expect(document.title, 'studio 概述');
      expect(document.docsetId, 'studio-handbook');
      expect(document.order, 1);
      expect(document.content, contains('用户旅程'));
    });

    test('saveDocument 持久化到本地覆盖层——重载取新内容', () async {
      const LocalDocumentRepository repo = LocalDocumentRepository();
      final Document original = await repo.loadDocument(
        'studio-handbook',
        'studio-guide',
      );
      final Document updated = original.copyWith(
        content: '# 修改后的运行与构建\n\n保存生效。',
        status: '待完善',
      );
      await repo.saveDocument(updated);

      final Document reloaded = await repo.loadDocument(
        'studio-handbook',
        'studio-guide',
      );
      expect(reloaded.content, contains('保存生效'));
      expect(reloaded.status, '待完善');
    });

    test('保存后章节目录状态合并——TOC 下次加载看到新状态', () async {
      const LocalDocumentRepository repo = LocalDocumentRepository();
      final Document original = await repo.loadDocument(
        'studio-handbook',
        'studio-guide',
      );
      await repo.saveDocument(original.copyWith(status: '待完善'));

      final DocumentSet docset = await repo.loadDocumentSet('studio-handbook');
      final DocumentRef guide = docset.chapters
          .firstWhere((DocumentRef ref) => ref.id == 'studio-guide');
      expect(guide.status, '待完善');
    });

    test('覆盖层保存不污染其他章节', () async {
      const LocalDocumentRepository repo = LocalDocumentRepository();
      final Document guide = await repo.loadDocument(
        'studio-handbook',
        'studio-guide',
      );
      await repo.saveDocument(guide.copyWith(content: '仅改第二章'));

      final Document overview = await repo.loadDocument(
        'studio-handbook',
        'studio-overview',
      );
      expect(overview.content, contains('用户旅程'));
    });
  });
}
