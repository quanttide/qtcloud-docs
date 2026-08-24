// 文档服务端 API 客户端
//
// 对接 provider（文档服务端）的文档接口（预留）：
//   GET /documents → {"documents": [Document, ...]}
//
// baseUrl 默认按平台推导：Android 模拟器经 10.0.2.2 访问宿主机，
// 其余平台默认 localhost；可用 --dart-define=QTCLOUD_DOCS_API_BASE_URL=... 覆盖
// （部署流水线经 repo 级变量注入生产地址）。
//
// 注：provider 尚未实现，本文件为「未来恢复 API 即切换注入」的骨架。

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/document.dart';

/// API 调用异常。
class DocumentApiException implements Exception {
  const DocumentApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'DocumentApiException($statusCode): $message';
}

/// 文档 API 客户端（预留）。
class DocumentApi {
  DocumentApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl = baseUrl ?? defaultBaseUrl();

  final http.Client _client;
  final String baseUrl;

  static String defaultBaseUrl() {
    const String fromEnv = String.fromEnvironment('QTCLOUD_DOCS_API_BASE_URL');
    if (fromEnv.isNotEmpty) {
      return fromEnv;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  /// 文档清单：GET /documents
  Future<List<Document>> fetchDocuments() async {
    final http.Response response = await _client
        .get(Uri.parse('$baseUrl/documents'))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw DocumentApiException(response.statusCode, _errorMessage(response));
    }
    final Map<String, dynamic> body =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final List<dynamic> items = body['documents'] as List<dynamic>? ?? [];
    return items
        .map((dynamic item) => Document.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  String _errorMessage(http.Response response) {
    try {
      final Map<String, dynamic> body =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      return body['error'] as String? ?? 'HTTP ${response.statusCode}';
    } on FormatException {
      return 'HTTP ${response.statusCode}';
    }
  }
}
