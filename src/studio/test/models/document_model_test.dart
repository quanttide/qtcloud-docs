// 文档模型单元测试：JSON 序列化往返 + 缺省字段默认值 + copyWith

import 'package:flutter_test/flutter_test.dart';

import 'package:studio/models/document.dart';

void main() {
  group('Document', () {
    test('fromJson 解析完整字段（含 docsetId/order）', () {
      final Document doc = Document.fromJson({
        'id': 'feishu-pull',
        'name': 'feishu-pull',
        'title': '飞书文档拉取与整理',
        'type': '意图',
        'status': '待完善',
        'content': '# 标题',
        'path': 'docs/dev-guide/',
        'docsetId': 'feishu-pull',
        'order': 1,
      });
      expect(doc.id, 'feishu-pull');
      expect(doc.name, 'feishu-pull');
      expect(doc.title, '飞书文档拉取与整理');
      expect(doc.type, '意图');
      expect(doc.status, '待完善');
      expect(doc.path, 'docs/dev-guide/');
      expect(doc.docsetId, 'feishu-pull');
      expect(doc.order, 1);
    });

    test('fromJson 缺省字段有默认值', () {
      final Document doc = Document.fromJson({
        'id': 'x',
        'name': 'x',
        'title': 't',
      });
      expect(doc.type, '');
      expect(doc.status, '骨架');
      expect(doc.content, '');
      expect(doc.path, '');
      expect(doc.docsetId, '');
      expect(doc.order, 0);
    });

    test('toJson/fromJson 往返一致', () {
      const Document doc = Document(
        id: 'studio-overview',
        name: 'studio-overview',
        title: 'studio 概述',
        type: '手册',
        status: '骨架',
        content: '# 概述',
        path: 'src/studio/README.md',
        docsetId: 'studio-handbook',
        order: 1,
      );
      final Document roundTrip = Document.fromJson(doc.toJson());
      expect(roundTrip.id, doc.id);
      expect(roundTrip.name, doc.name);
      expect(roundTrip.title, doc.title);
      expect(roundTrip.type, doc.type);
      expect(roundTrip.status, doc.status);
      expect(roundTrip.content, doc.content);
      expect(roundTrip.path, doc.path);
      expect(roundTrip.docsetId, doc.docsetId);
      expect(roundTrip.order, doc.order);
    });

    test('copyWith 仅替换指定字段', () {
      const Document doc = Document(
        id: 'c1',
        name: 'c1',
        title: '第一章',
        type: '手册',
        status: '骨架',
        content: '旧内容',
        docsetId: 'handbook',
        order: 1,
      );
      final Document updated = doc.copyWith(content: '新内容', status: '可发布');
      expect(updated.id, 'c1');
      expect(updated.content, '新内容');
      expect(updated.status, '可发布');
      expect(updated.title, '第一章');
      expect(updated.docsetId, 'handbook');
      expect(updated.order, 1);
    });
  });
}
