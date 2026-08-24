// 文档模型单元测试

import 'package:flutter_test/flutter_test.dart';

import 'package:studio/models/document.dart';

void main() {
  group('Document', () {
    test('fromJson 解析完整字段', () {
      final Document doc = Document.fromJson({
        'id': 'feishu-pull',
        'name': 'feishu-pull',
        'title': '飞书文档拉取与整理',
        'type': '意图',
        'status': '待完善',
        'content': '# 标题',
        'path': 'docs/dev-guide/',
      });
      expect(doc.id, 'feishu-pull');
      expect(doc.name, 'feishu-pull');
      expect(doc.title, '飞书文档拉取与整理');
      expect(doc.type, '意图');
      expect(doc.status, '待完善');
      expect(doc.path, 'docs/dev-guide/');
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
    });
  });
}
