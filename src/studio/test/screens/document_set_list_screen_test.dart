// 文档集列表页 Widget 测试：
// 网格卡片渲染 / 空状态 / 加载失败+重试 / 点击跳转 / 下拉刷新

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studio/models/document.dart';
import 'package:studio/models/document_set.dart';
import 'package:studio/repositories/document_repository.dart';
import 'package:studio/screens/document_set_list_screen.dart';
import 'package:studio/screens/document_set_screen.dart';
import 'package:studio/states/document_set_list_cubit.dart';

import '../helpers/fixtures.dart';

/// 计数仓储：统计 loadDocumentSets 调用（下拉刷新断言）。
class _CountingRepository extends InMemoryDocumentRepository {
  _CountingRepository()
    : super(docsets: [handbookDocset()], documents: [chapter1(), chapter2()]);

  int loadSetsCalls = 0;

  @override
  Future<List<DocumentSet>> loadDocumentSets() async {
    loadSetsCalls++;
    return super.loadDocumentSets();
  }
}

/// 首次失败、重试成功的仓储。
class _FlakyRepository implements DocumentRepository {
  int calls = 0;

  @override
  Future<List<DocumentSet>> loadDocumentSets() async {
    calls++;
    if (calls == 1) {
      throw DocumentRepositoryException('网络错误');
    }
    return [handbookDocset()];
  }

  @override
  Future<DocumentSet> loadDocumentSet(String id) async =>
      throw UnimplementedError();

  @override
  Future<Document> loadDocument(String docsetId, String docId) async =>
      throw UnimplementedError();

  @override
  Future<void> saveDocument(Document document) async {}
}

Future<void> pumpList(WidgetTester tester, DocumentRepository repository) async {
  await tester.pumpWidget(
    MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => DocumentSetListCubit(repository)..load(),
          ),
        ],
        child: DocumentSetListScreen(repository: repository),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('网格渲染：title + type/status 徽标', (WidgetTester tester) async {
    final InMemoryDocumentRepository repo = InMemoryDocumentRepository(
      docsets: [
        const DocumentSet(
          id: 'handbook',
          title: 'studio 客户端手册',
          type: '手册',
          status: '骨架',
        ),
      ],
    );
    await pumpList(tester, repo);

    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('studio 客户端手册'), findsOneWidget);
    expect(find.text('手册'), findsOneWidget);
    expect(find.text('骨架'), findsOneWidget);
    // 首字图标
    expect(find.text('s'), findsOneWidget);
  });

  testWidgets('空状态：暂无文档集', (WidgetTester tester) async {
    await pumpList(tester, InMemoryDocumentRepository());
    expect(find.text('暂无文档集'), findsOneWidget);
  });

  testWidgets('加载失败 + 重试成功', (WidgetTester tester) async {
    await pumpList(tester, _FlakyRepository());
    expect(find.text('加载文档集失败'), findsOneWidget);
    expect(find.textContaining('网络错误'), findsOneWidget);

    await tester.tap(find.text('重试'));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('studio 客户端手册'), findsOneWidget);
  });

  testWidgets('点击卡片跳转文档集页', (WidgetTester tester) async {
    final InMemoryDocumentRepository repo = handbookRepository();
    await pumpList(tester, repo);

    await tester.tap(find.text('studio 客户端手册'));
    await tester.pumpAndSettle();

    // 已进入 DocumentSetScreen（桌面布局默认按测试视口宽度判定）
    expect(find.byType(DocumentSetScreen), findsOneWidget);
    // AppBar 标题 + 默认选中第一章（阅读器内容）
    expect(find.text('studio 客户端手册'), findsWidgets);
    expect(find.textContaining('概述内容'), findsOneWidget);
  });

  testWidgets('下拉刷新触发重新加载', (WidgetTester tester) async {
    final _CountingRepository repo = _CountingRepository();
    await pumpList(tester, repo);
    expect(repo.loadSetsCalls, 1);

    await tester.fling(
      find.byType(GridView),
      const Offset(0, 300),
      1000,
    );
    await tester.pumpAndSettle();
    expect(repo.loadSetsCalls, greaterThanOrEqualTo(2));
  });
}
