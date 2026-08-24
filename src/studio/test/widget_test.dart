// Widget 测试：应用入口渲染文档集列表（内存仓储注入）

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studio/main.dart';

import 'helpers/fixtures.dart';

void main() {
  testWidgets('DocsApp 渲染文档集网格列表', (WidgetTester tester) async {
    await tester.pumpWidget(DocsApp(repository: handbookRepository()));
    await tester.pumpAndSettle();

    expect(find.text('文档管理器'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('studio 客户端手册'), findsOneWidget);
    expect(find.text('手册'), findsOneWidget);
    expect(find.text('骨架'), findsOneWidget);
  });
}
