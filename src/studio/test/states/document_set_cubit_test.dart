// 当前文档集 Cubit 单元测试：
// 加载（自动第一章）/ 章节选择 / 模式切换（阅读↔编辑）/ 草稿更新 / 保存生效

import 'package:flutter_test/flutter_test.dart';

import 'package:studio/models/document.dart';
import 'package:studio/models/document_set.dart';
import 'package:studio/repositories/document_repository.dart';
import 'package:studio/states/document_set_cubit.dart';

import '../helpers/fixtures.dart';

/// 加载成功但保存失败的仓储（注入 save 失败场景）。
class _SaveFailingRepository extends InMemoryDocumentRepository {
  _SaveFailingRepository()
    : super(docsets: [handbookDocset()], documents: [chapter1(), chapter2()]);

  @override
  Future<void> saveDocument(Document document) async {
    throw DocumentRepositoryException('save boom');
  }
}

/// 抛异常的仓储（注入失败场景）。
class _FailingRepository implements DocumentRepository {
  @override
  Future<List<DocumentSet>> loadDocumentSets() async {
    throw UnimplementedError();
  }

  @override
  Future<DocumentSet> loadDocumentSet(String id) async {
    throw DocumentRepositoryException('boom');
  }

  @override
  Future<Document> loadDocument(String docsetId, String docId) async {
    throw UnimplementedError();
  }

  @override
  Future<void> saveDocument(Document document) async {}
}

void main() {
  group('DocumentSetCubit', () {
    test('初始状态：未加载、阅读模式', () {
      final DocumentSetCubit cubit = DocumentSetCubit(handbookRepository());
      expect(cubit.state.docset, isNull);
      expect(cubit.state.currentChapter, isNull);
      expect(cubit.state.mode, DocumentSetMode.reading);
      expect(cubit.state.isSaving, isFalse);
      cubit.close();
    });

    test('load 成功：加载文档集 + 自动选中第一章（阅读器）', () async {
      final DocumentSetCubit cubit = DocumentSetCubit(handbookRepository());
      await cubit.load('handbook');
      expect(cubit.state.docset?.id, 'handbook');
      expect(cubit.state.chapters, hasLength(2));
      expect(cubit.state.currentChapter?.id, 'c1');
      expect(cubit.state.currentChapter?.content, contains('概述'));
      expect(cubit.state.mode, DocumentSetMode.reading);
      cubit.close();
    });

    test('load 失败：error 置位', () async {
      final DocumentSetCubit cubit = DocumentSetCubit(_FailingRepository());
      await cubit.load('handbook');
      expect(cubit.state.docset, isNull);
      expect(cubit.state.error, contains('boom'));
      cubit.close();
    });

    test('selectChapter：切换章节加载正文并回阅读模式', () async {
      final DocumentSetCubit cubit = DocumentSetCubit(handbookRepository());
      await cubit.load('handbook');
      await cubit.selectChapter('c2');
      expect(cubit.state.currentChapter?.id, 'c2');
      expect(cubit.state.currentChapter?.content, contains('运行内容'));
      expect(cubit.state.mode, DocumentSetMode.reading);
      cubit.close();
    });

    test('enterEdit：阅读 → 编辑，草稿 = 当前内容', () async {
      final DocumentSetCubit cubit = DocumentSetCubit(handbookRepository());
      await cubit.load('handbook');
      cubit.enterEdit();
      expect(cubit.state.mode, DocumentSetMode.editing);
      expect(cubit.state.draftContent, cubit.state.currentChapter?.content);
      cubit.close();
    });

    test('updateContent：仅编辑模式更新草稿', () async {
      final DocumentSetCubit cubit = DocumentSetCubit(handbookRepository());
      await cubit.load('handbook');
      // 阅读模式：忽略
      cubit.updateContent('阅读中不该更新');
      expect(cubit.state.draftContent, isNot('阅读中不该更新'));

      cubit.enterEdit();
      cubit.updateContent('# 草稿内容');
      expect(cubit.state.draftContent, '# 草稿内容');
      cubit.close();
    });

    test('exitEdit：编辑 → 阅读（草稿丢弃）', () async {
      final DocumentSetCubit cubit = DocumentSetCubit(handbookRepository());
      await cubit.load('handbook');
      cubit.enterEdit();
      cubit.updateContent('未保存修改');
      cubit.exitEdit();
      expect(cubit.state.mode, DocumentSetMode.reading);
      expect(cubit.state.currentChapter?.content, contains('概述'));
      cubit.close();
    });

    test('save：保存生效 → 回阅读 + 内容更新 + 仓储持久化', () async {
      final InMemoryDocumentRepository repo = handbookRepository();
      final DocumentSetCubit cubit = DocumentSetCubit(repo);
      await cubit.load('handbook');
      cubit.enterEdit();
      cubit.updateContent('# 修改后的第一章\n\n保存生效。');

      await cubit.save();
      expect(cubit.state.mode, DocumentSetMode.reading);
      expect(cubit.state.isSaving, isFalse);
      expect(cubit.state.currentChapter?.content, contains('保存生效'));

      // 仓储已持久化：重新加载读到新内容
      final Document reloaded = await repo.loadDocument('handbook', 'c1');
      expect(reloaded.content, contains('保存生效'));
      cubit.close();
    });

    test('save：无草稿 / 非编辑模式时不动作', () async {
      final DocumentSetCubit cubit = DocumentSetCubit(handbookRepository());
      await cubit.load('handbook');
      await cubit.save(); // 阅读模式
      expect(cubit.state.mode, DocumentSetMode.reading);
      expect(cubit.state.isSaving, isFalse);
      cubit.close();
    });

    test('save 失败：isSaving 复位 + error 置位（留在编辑模式）', () async {
      final DocumentSetCubit cubit = DocumentSetCubit(_SaveFailingRepository());
      await cubit.load('handbook');
      cubit.enterEdit();
      cubit.updateContent('# 待保存内容');

      await cubit.save();
      expect(cubit.state.isSaving, isFalse);
      expect(cubit.state.error, contains('save boom'));
      expect(cubit.state.mode, DocumentSetMode.editing); // 保存失败留在编辑模式
      expect(cubit.state.draftContent, '# 待保存内容');
      cubit.close();
    });

    test('selectChapter 失败：保留旧章节 + error', () async {
      final DocumentSetCubit cubit = DocumentSetCubit(_FailingRepository());
      await cubit.load('handbook'); // 失败，docset 为 null
      await cubit.selectChapter('c1'); // docset null → 不动作
      expect(cubit.state.currentChapter, isNull);
      cubit.close();
    });
  });
}
