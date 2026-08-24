// 文档集列表 Cubit 单元测试：加载成功 / 加载失败 / 重试

import 'package:flutter_test/flutter_test.dart';

import 'package:studio/models/document.dart';
import 'package:studio/models/document_set.dart';
import 'package:studio/repositories/document_repository.dart';
import 'package:studio/states/document_set_list_cubit.dart';

import '../helpers/fixtures.dart';

/// 抛异常的仓储（注入失败场景）。
class _FailingRepository implements DocumentRepository {
  @override
  Future<List<DocumentSet>> loadDocumentSets() async {
    throw DocumentRepositoryException('boom');
  }

  @override
  Future<DocumentSet> loadDocumentSet(String id) async {
    throw UnimplementedError();
  }

  @override
  Future<Document> loadDocument(String docsetId, String docId) async {
    throw UnimplementedError();
  }

  @override
  Future<void> saveDocument(Document document) async {}
}

void main() {
  group('DocumentSetListCubit', () {
    test('初始状态：空列表、未加载', () {
      final DocumentSetListCubit cubit = DocumentSetListCubit(
        InMemoryDocumentRepository(),
      );
      expect(cubit.state.docsets, isEmpty);
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.error, isNull);
      cubit.close();
    });

    test('load 成功：加载文档集列表（按状态排序）', () async {
      final DocumentSetListCubit cubit = DocumentSetListCubit(
        InMemoryDocumentRepository(docsets: sortedDocsetSamples()),
      );
      await cubit.load();
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.error, isNull);
      expect(
        cubit.state.docsets.map((DocumentSet ds) => ds.id).toList(),
        ['published', 'ready', 'wip', 'skeleton'],
      );
      cubit.close();
    });

    test('load 失败：error 置位（可重试）', () async {
      final DocumentSetListCubit cubit = DocumentSetListCubit(
        _FailingRepository(),
      );
      await cubit.load();
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.error, contains('boom'));
      expect(cubit.state.docsets, isEmpty);
      cubit.close();
    });

    test('成功加载后 error 为空', () async {
      final DocumentSetListCubit cubit = DocumentSetListCubit(
        InMemoryDocumentRepository(docsets: [handbookDocset()]),
      );
      await cubit.load();
      expect(cubit.state.docsets, hasLength(1));
      expect(cubit.state.error, isNull);
      cubit.close();
    });
  });
}
