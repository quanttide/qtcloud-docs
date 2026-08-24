// 文档集页 Widget 测试：
// 桌面分栏（左 TOC 右内容）/ 手机抽屉 / 章节选择 / 阅读-编辑切换 / 保存生效 / 上一章下一章

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studio/repositories/document_repository.dart';
import 'package:studio/screens/document_set_screen.dart';
import 'package:studio/views/editor_view.dart';
import 'package:studio/views/reader_view.dart';
import 'package:studio/views/toc_view.dart';

import '../helpers/fixtures.dart';

Future<void> pumpDocSet(
  WidgetTester tester,
  DocumentRepository repository, {
  Size size = const Size(1280, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      home: DocumentSetScreen(docsetId: 'handbook', repository: repository),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('桌面分栏：左 TOC + 右阅读器（默认第一章）', (WidgetTester tester) async {
    await pumpDocSet(tester, handbookRepository());

    // 分栏：TocView 与 ReaderView 同屏
    expect(find.byType(TocView), findsOneWidget);
    expect(find.byType(ReaderView), findsOneWidget);
    // TOC 章节 + 内容
    expect(find.text('第一章 概述'), findsWidgets);
    expect(find.text('第二章 运行与构建'), findsWidgets);
    expect(find.textContaining('概述内容'), findsOneWidget);
    // AppBar 模式切换按钮（编辑）
    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
  });

  testWidgets('手机：TOC 折叠为抽屉，点开选择章节', (WidgetTester tester) async {
    await pumpDocSet(
      tester,
      handbookRepository(),
      size: const Size(400, 800),
    );

    // 初始无 TOC（抽屉收起）
    expect(find.byType(TocView), findsNothing);
    expect(find.textContaining('概述内容'), findsOneWidget);

    // 打开抽屉
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.byType(TocView), findsOneWidget);

    // 选第二章 → 抽屉收起 + 内容切换
    await tester.tap(find.widgetWithText(ListTile, '第二章 运行与构建'));
    await tester.pumpAndSettle();
    expect(find.byType(TocView), findsNothing);
    expect(find.textContaining('运行内容'), findsOneWidget);
  });

  testWidgets('章节选择：TOC 点击切换阅读内容', (WidgetTester tester) async {
    await pumpDocSet(tester, handbookRepository());

    await tester.tap(find.widgetWithText(ListTile, '第二章 运行与构建'));
    await tester.pumpAndSettle();
    expect(find.textContaining('运行内容'), findsOneWidget);

    await tester.tap(find.widgetWithText(ListTile, '第一章 概述'));
    await tester.pumpAndSettle();
    expect(find.textContaining('概述内容'), findsOneWidget);
  });

  testWidgets('上一章/下一章导航', (WidgetTester tester) async {
    await pumpDocSet(tester, handbookRepository());

    // 第一章 → 下一章
    await tester.tap(
      find.widgetWithText(TextButton, '第二章 运行与构建'),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('运行内容'), findsOneWidget);

    // 第二章 → 上一章
    await tester.tap(find.widgetWithText(TextButton, '第一章 概述'));
    await tester.pumpAndSettle();
    expect(find.textContaining('概述内容'), findsOneWidget);
  });

  testWidgets('编辑-保存：输入草稿 → 保存生效回阅读（仓储持久化）', (WidgetTester tester) async {
    final InMemoryDocumentRepository repo = handbookRepository();
    await pumpDocSet(tester, repo);

    // 进入编辑
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(EditorView), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    // 输入草稿
    await tester.enterText(
      find.byType(TextField),
      '# 编辑后的第一章\n\n保存生效。',
    );
    await tester.pumpAndSettle();

    // 保存 → 回阅读 + 内容生效
    await tester.tap(find.widgetWithText(FilledButton, '保存'));
    await tester.pumpAndSettle();
    expect(find.byType(EditorView), findsNothing);
    expect(find.byType(ReaderView), findsOneWidget);
    expect(find.textContaining('保存生效'), findsOneWidget);

    // 仓储已持久化
    final doc = await repo.loadDocument('handbook', 'c1');
    expect(doc.content, contains('保存生效'));
  });

  testWidgets('取消：丢弃草稿回阅读', (WidgetTester tester) async {
    await pumpDocSet(tester, handbookRepository());

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '不保存的内容');
    await tester.pumpAndSettle();

    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.byType(EditorView), findsNothing);
    expect(find.textContaining('概述内容'), findsOneWidget);
    expect(find.textContaining('不保存的内容'), findsNothing);
  });

  testWidgets('文档集加载失败：错误视图 + 重试', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: DocumentSetScreen(
          docsetId: 'nope',
          repository: handbookRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('加载文档集失败'), findsOneWidget);
  });
}
