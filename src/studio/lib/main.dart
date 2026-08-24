// 量潮文档工程云入口

import 'package:flutter/material.dart';

import 'screens/document_list.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'services/document_store.dart';

void main() {
  runApp(const DocsApp());
}

class DocsApp extends StatelessWidget {
  const DocsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '量潮文档工程云',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const AuthGate(),
    );
  }
}

// 登录门禁：未登录显示登录页；登录后进入主框架（文档管理器）。
// 说明：本地标本数据源不强制登录，登录态用于未来恢复服务端 API 时切换注入。
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthService _auth = AuthService();

  @override
  Widget build(BuildContext context) {
    // 当前文档管理器以本地标本数据源为主，直接进入主框架；
    // 登录页保留（LoginScreen 定义于 screens/login_screen.dart），
    // 恢复服务端 API 后在此接入登录门禁（参考 qtcloud-delib 的 AuthGate）。
    return const MainShell();
  }
}

// 主框架：文档管理器单一视图
class MainShell extends StatelessWidget {
  const MainShell({super.key, this.store});

  /// 文档数据源（测试可注入替身，默认本地标本）
  final DocumentStore? store;

  @override
  Widget build(BuildContext context) {
    return DocumentScreen(store: store);
  }
}
