// 量潮文档工程云入口（studio）
//
// 用户旅程：文档集列表 → 点开 = 阅读器 → 编辑模式 = 编辑器 → 保存生效。
// 接线：Repository（默认本地标本 + 本地持久化）注入 Cubit（BlocProvider），
// 页面经 Bloc 驱动；未来恢复服务端 API 时新增 ApiDocumentRepository 实现切换注入即可。

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'repositories/document_repository.dart';
import 'screens/document_set_list_screen.dart';
import 'states/document_set_list_cubit.dart';

void main() {
  runApp(const DocsApp());
}

class DocsApp extends StatelessWidget {
  const DocsApp({super.key, this.repository});

  /// 文档仓储（测试可注入替身，默认本地标本 + 本地持久化）
  final DocumentRepository? repository;

  @override
  Widget build(BuildContext context) {
    final DocumentRepository repo =
        repository ?? const LocalDocumentRepository();
    return MaterialApp(
      title: '量潮文档工程云',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => DocumentSetListCubit(repo)..load(),
          ),
        ],
        child: DocumentSetListScreen(repository: repo),
      ),
    );
  }
}
