// 文档集模型单元测试：DocumentSet / DocumentRef JSON 往返 + 排序

import 'package:flutter_test/flutter_test.dart';

import 'package:studio/models/document_set.dart';

void main() {
  group('DocumentRef', () {
    test('toJson/fromJson 往返一致', () {
      const DocumentRef ref = DocumentRef(
        id: 'c1',
        title: '第一章',
        status: '骨架',
        order: 1,
      );
      final DocumentRef roundTrip = DocumentRef.fromJson(ref.toJson());
      expect(roundTrip.id, 'c1');
      expect(roundTrip.title, '第一章');
      expect(roundTrip.status, '骨架');
      expect(roundTrip.order, 1);
    });

    test('fromJson 缺省字段有默认值', () {
      final DocumentRef ref = DocumentRef.fromJson({'id': 'c1'});
      expect(ref.title, '');
      expect(ref.status, '');
      expect(ref.order, 0);
    });
  });

  group('DocumentSet', () {
    test('fromJson 解析完整字段（含章节目录）', () {
      final DocumentSet docset = DocumentSet.fromJson({
        'id': 'studio-handbook',
        'title': 'studio 客户端手册',
        'type': '手册',
        'status': '骨架',
        'chapters': [
          {'id': 'c1', 'title': '第一章', 'status': '骨架', 'order': 1},
          {'id': 'c2', 'title': '第二章', 'status': '骨架', 'order': 2},
        ],
      });
      expect(docset.id, 'studio-handbook');
      expect(docset.title, 'studio 客户端手册');
      expect(docset.type, '手册');
      expect(docset.status, '骨架');
      expect(docset.chapters, hasLength(2));
      expect(docset.chapters.first.id, 'c1');
      expect(docset.chapters.first.order, 1);
    });

    test('toJson/fromJson 往返一致', () {
      const DocumentSet docset = DocumentSet(
        id: 'handbook',
        title: 'studio 客户端手册',
        type: '手册',
        status: '骨架',
        chapters: [
          DocumentRef(id: 'c1', title: '第一章', status: '骨架', order: 1),
          DocumentRef(id: 'c2', title: '第二章', status: '骨架', order: 2),
        ],
      );
      final DocumentSet roundTrip = DocumentSet.fromJson(docset.toJson());
      expect(roundTrip.id, docset.id);
      expect(roundTrip.title, docset.title);
      expect(roundTrip.type, docset.type);
      expect(roundTrip.status, docset.status);
      expect(roundTrip.chapters, hasLength(2));
      expect(roundTrip.chapters[0].id, 'c1');
      expect(roundTrip.chapters[1].id, 'c2');
    });

    test('sortedChapters 按 order 升序', () {
      const DocumentSet docset = DocumentSet(
        id: 'handbook',
        title: '手册',
        chapters: [
          DocumentRef(id: 'c2', title: '第二章', order: 2),
          DocumentRef(id: 'c1', title: '第一章', order: 1),
          DocumentRef(id: 'c3', title: '第三章', order: 3),
        ],
      );
      final List<DocumentRef> sorted = docset.sortedChapters;
      expect(sorted.map((DocumentRef ref) => ref.id), ['c1', 'c2', 'c3']);
    });

    test('sortRank：已上线 > 可发布 > 待完善 > 骨架', () {
      const DocumentSet published = DocumentSet(
        id: 'a',
        title: 'a',
        status: '已上线',
      );
      const DocumentSet ready = DocumentSet(id: 'b', title: 'b', status: '可发布');
      const DocumentSet wip = DocumentSet(id: 'c', title: 'c', status: '待完善');
      const DocumentSet skeleton = DocumentSet(
        id: 'd',
        title: 'd',
        status: '骨架',
      );
      expect(published.sortRank, greaterThan(ready.sortRank));
      expect(ready.sortRank, greaterThan(wip.sortRank));
      expect(wip.sortRank, greaterThan(skeleton.sortRank));
    });

    test('copyWith 仅替换指定字段', () {
      const DocumentSet docset = DocumentSet(
        id: 'handbook',
        title: '旧标题',
        status: '骨架',
      );
      final DocumentSet updated = docset.copyWith(
        status: '可发布',
        chapters: [const DocumentRef(id: 'c1', title: '第一章', order: 1)],
      );
      expect(updated.id, 'handbook');
      expect(updated.title, '旧标题');
      expect(updated.status, '可发布');
      expect(updated.chapters, hasLength(1));
    });
  });
}
