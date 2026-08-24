// Widget 测试：文档管理器渲染本地标本

import 'package:flutter_test/flutter_test.dart';

import 'package:studio/main.dart';

void main() {
  testWidgets('文档管理器渲染入口', (WidgetTester tester) async {
    await tester.pumpWidget(const DocsApp());
    expect(find.text('量潮文档工程云'), findsWidgets);
  });
}
