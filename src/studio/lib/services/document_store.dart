// 文档数据源抽象与本地实现
//
// 前后端解耦：客户端内置文档标本（assets/data/*.json），离线可用，
// 不依赖服务端 API。DocumentApi（服务端对接）代码保留，作为
// DocumentStore 的另一实现，未来恢复 API 时切换注入即可。

import 'dart:convert';

import 'package:flutter/services.dart' show AssetManifest, rootBundle;

import '../models/document.dart';

/// 数据源异常。
class DocumentStoreException implements Exception {
  const DocumentStoreException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 文档数据源抽象：UI 只依赖此接口。
abstract class DocumentStore {
  /// 文档清单（按 name 排序）。
  Future<List<Document>> fetchDocuments();
}

/// 本地标本数据源：读取打包进客户端的文档标本。
///
/// 经 AssetManifest 动态发现 assets/data/*.json，新增标本无需改代码。
class AssetDocumentStore implements DocumentStore {
  const AssetDocumentStore();

  static const String _assetDir = 'assets/data';

  @override
  Future<List<Document>> fetchDocuments() async {
    final AssetManifest manifest =
        await AssetManifest.loadFromAssetBundle(rootBundle);
    final List<String> keys = manifest
        .listAssets()
        .where((String key) =>
            key.startsWith('$_assetDir/') && key.endsWith('.json'))
        .toList()
      ..sort();

    final List<Document> documents = [];
    for (final String key in keys) {
      final String raw = await rootBundle.loadString(key);
      final Map<String, dynamic> json = jsonDecode(raw) as Map<String, dynamic>;
      documents.add(Document.fromJson(json));
    }
    return documents;
  }
}
