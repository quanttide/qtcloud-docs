// 文档仓储（DDD——接口 + 本地/内存实现）
//
// 领域层（states/views）只依赖 DocumentRepository 抽象，不依赖具体实现；
// 实现可注入：LocalDocumentRepository（内置标本 + 本地持久化）用于生产，
// InMemoryDocumentRepository 用于测试。未来恢复服务端 API 时新增
// ApiDocumentRepository 实现切换注入即可（对应旧 services/document_api.dart 骨架）。

import 'dart:convert';

import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/document.dart';
import '../models/document_set.dart';

/// 仓储异常。
class DocumentRepositoryException implements Exception {
  const DocumentRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 文档仓储抽象：文档集列表 / 文档集（含章节目录）/ 单篇加载 / 保存。
abstract class DocumentRepository {
  /// 文档集列表（不含章节正文）。
  Future<List<DocumentSet>> loadDocumentSets();

  /// 文档集（含章节目录引用）。
  Future<DocumentSet> loadDocumentSet(String id);

  /// 单篇文档（章节正文）。
  Future<Document> loadDocument(String docsetId, String docId);

  /// 保存文档（编辑后生效，持久化）。
  Future<void> saveDocument(Document document);
}

/// 内存仓储：测试注入用。数据在构造时给定，saveDocument 直接变更内存。
class InMemoryDocumentRepository implements DocumentRepository {
  InMemoryDocumentRepository({
    List<DocumentSet>? docsets,
    List<Document>? documents,
  }) : _docsets = {
         for (final DocumentSet ds in docsets ?? const []) ds.id: ds,
       },
       _documents = {
         for (final Document d in documents ?? const []) '${d.docsetId}/${d.id}': d,
       };

  final Map<String, DocumentSet> _docsets;
  final Map<String, Document> _documents;

  @override
  Future<List<DocumentSet>> loadDocumentSets() async {
    final List<DocumentSet> list = _docsets.values.toList()
      ..sort((DocumentSet a, DocumentSet b) => b.sortRank.compareTo(a.sortRank));
    return list;
  }

  @override
  Future<DocumentSet> loadDocumentSet(String id) async {
    final DocumentSet? docset = _docsets[id];
    if (docset == null) {
      throw DocumentRepositoryException('文档集不存在: $id');
    }
    return docset;
  }

  @override
  Future<Document> loadDocument(String docsetId, String docId) async {
    final Document? document = _documents['$docsetId/$docId'];
    if (document == null) {
      throw DocumentRepositoryException('文档不存在: $docsetId/$docId');
    }
    return document;
  }

  @override
  Future<void> saveDocument(Document document) async {
    _documents['${document.docsetId}/${document.id}'] = document;
  }
}

/// 本地仓储：内置文档标本（assets/data/）+ 本地持久化覆盖层（shared_preferences）。
///
/// - 种子读取：assets/data/docsets/*.json（文档集）+ assets/data/documents/*.json（章节）
///   （经 AssetManifest 动态发现，新增标本无需改代码）；
/// - 保存写入：编辑后的文档以「docsetId/docId → Document」映射整体序列化为 JSON，
///   一次 setString 原子写盘（Web=localStorage / 移动端=本地文件），
///   加载时优先取覆盖层（保存生效的草稿），未保存的回落种子。
class LocalDocumentRepository implements DocumentRepository {
  const LocalDocumentRepository();

  static const String _docsetsDir = 'assets/data/docsets';
  static const String _documentsDir = 'assets/data/documents';
  static const String _overlayKey = 'qtcloud_docs_documents_overlay';

  /// 覆盖层（已保存文档）：docsetId/docId → Document
  Future<Map<String, Document>> _loadOverlay() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_overlayKey);
    if (raw == null || raw.isEmpty) {
      return <String, Document>{};
    }
    final Map<String, dynamic> json =
        jsonDecode(raw) as Map<String, dynamic>;
    return json.map(
      (String key, dynamic value) =>
          MapEntry(key, Document.fromJson(value as Map<String, dynamic>)),
    );
  }

  /// 覆盖层整体原子写：读全量 → 更新单条 → 一次 setString。
  Future<void> _saveOverlay(Map<String, Document> overlay) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> json = overlay.map(
      (String key, Document doc) => MapEntry(key, doc.toJson()),
    );
    await prefs.setString(_overlayKey, jsonEncode(json));
  }

  Future<List<String>> _assetFiles(String dir, String suffix) async {
    final AssetManifest manifest =
        await AssetManifest.loadFromAssetBundle(rootBundle);
    return manifest
        .listAssets()
        .where((String key) =>
            key.startsWith('$dir/') && key.endsWith(suffix))
        .toList()
      ..sort();
  }

  Future<Map<String, dynamic>> _readAssetJson(String key) async {
    final String raw = await rootBundle.loadString(key);
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<Document> _loadSeedDocument(String docId) async {
    final List<String> keys =
        await _assetFiles(_documentsDir, '$docId.json');
    if (keys.isEmpty) {
      throw DocumentRepositoryException('文档不存在: $docId');
    }
    return Document.fromJson(await _readAssetJson(keys.first));
  }

  @override
  Future<List<DocumentSet>> loadDocumentSets() async {
    final List<String> keys = await _assetFiles(_docsetsDir, '.json');
    final List<DocumentSet> docsets = [];
    for (final String key in keys) {
      final Map<String, dynamic> json = await _readAssetJson(key);
      final DocumentSet seed = DocumentSet.fromJson(json);
      docsets.add(await _applyOverlayToDocset(seed));
    }
    docsets.sort((DocumentSet a, DocumentSet b) => b.sortRank.compareTo(a.sortRank));
    return docsets;
  }

  @override
  Future<DocumentSet> loadDocumentSet(String id) async {
    final List<String> keys = await _assetFiles(_docsetsDir, '$id.json');
    if (keys.isEmpty) {
      throw DocumentRepositoryException('文档集不存在: $id');
    }
    final DocumentSet seed =
        DocumentSet.fromJson(await _readAssetJson(keys.first));
    return _applyOverlayToDocset(seed);
  }

  /// 把覆盖层（已保存文档）的状态合并进章节目录引用——保存生效后下次加载可见新状态。
  Future<DocumentSet> _applyOverlayToDocset(DocumentSet docset) async {
    final Map<String, Document> overlay = await _loadOverlay();
    final List<DocumentRef> chapters = docset.chapters.map((DocumentRef ref) {
      final Document? saved = overlay['${docset.id}/${ref.id}'];
      if (saved == null) {
        return ref;
      }
      return DocumentRef(
        id: ref.id,
        title: saved.title.isNotEmpty ? saved.title : ref.title,
        status: saved.status.isNotEmpty ? saved.status : ref.status,
        order: saved.order != 0 ? saved.order : ref.order,
      );
    }).toList();
    return docset.copyWith(chapters: chapters);
  }

  @override
  Future<Document> loadDocument(String docsetId, String docId) async {
    final Map<String, Document> overlay = await _loadOverlay();
    final Document? saved = overlay['$docsetId/$docId'];
    if (saved != null) {
      return saved;
    }
    final Document seed = await _loadSeedDocument(docId);
    if (seed.docsetId.isNotEmpty && seed.docsetId != docsetId) {
      throw DocumentRepositoryException(
        '文档 $docId 不属于文档集 $docsetId',
      );
    }
    return seed;
  }

  @override
  Future<void> saveDocument(Document document) async {
    final Map<String, Document> overlay = await _loadOverlay();
    overlay['${document.docsetId}/${document.id}'] = document;
    await _saveOverlay(overlay);
  }
}
