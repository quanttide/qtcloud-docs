// 文档集模型（文档集 = 书级）
//
// 文档集是文档工程平台的组织单元：一本「书」包含若干章节（Document），
// 章节目录以轻量引用（DocumentRef）挂在文档集上，内容单独存放于 Document。
// 结构从实际文档工程语境中长出：
//   id       文档集唯一标识（UUID / slug）
//   title    标题（如：文档工程平台、studio 客户端手册）
//   type     类型（手册 / 教程 / 意图 / 章程 …）
//   status   生命周期状态（骨架 / 待完善 / 可发布 / 已上线）
//   chapters 章节目录（有序引用，顺序即阅读顺序）
// 与 docs/dev-guide/index.md（文档管理器）的状态机对齐。

/// 章节引用：文档集章节目录中的轻量条目（不携带正文内容）。
class DocumentRef {
  const DocumentRef({
    required this.id,
    required this.title,
    this.status = '',
    this.order = 0,
  });

  /// 章节文档 id（对应 Document.id）
  final String id;

  /// 章节标题
  final String title;

  /// 章节状态（TOC 徽标展示，保存生效后可更新）
  final String status;

  /// 章节序号（1 起）
  final int order;

  factory DocumentRef.fromJson(Map<String, dynamic> json) {
    return DocumentRef(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      status: json['status'] as String? ?? '',
      order: (json['order'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'title': title, 'status': status, 'order': order};
  }
}

/// 文档集（书级）。
class DocumentSet {
  const DocumentSet({
    required this.id,
    required this.title,
    this.type = '',
    this.status = '骨架',
    this.chapters = const [],
  });

  final String id;
  final String title;
  final String type;
  final String status;
  final List<DocumentRef> chapters;

  factory DocumentSet.fromJson(Map<String, dynamic> json) {
    return DocumentSet(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      type: json['type'] as String? ?? '',
      status: json['status'] as String? ?? '骨架',
      chapters: (json['chapters'] as List<dynamic>? ?? [])
          .map((dynamic item) =>
              DocumentRef.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'status': status,
      'chapters': chapters.map((DocumentRef ref) => ref.toJson()).toList(),
    };
  }

  DocumentSet copyWith({
    String? title,
    String? type,
    String? status,
    List<DocumentRef>? chapters,
  }) {
    return DocumentSet(
      id: id,
      title: title ?? this.title,
      type: type ?? this.type,
      status: status ?? this.status,
      chapters: chapters ?? this.chapters,
    );
  }

  /// 章节状态成熟度排序权重（用于文档集列表排序）。
  static const Map<String, int> statusRank = {
    '已上线': 4,
    '可发布': 3,
    '待完善': 2,
    '骨架': 1,
  };

  /// 列表排序键：已上线 > 可发布 > 待完善 > 骨架（同级保序）。
  int get sortRank => statusRank[status] ?? 0;

  /// 章节目录排序：按 order 升序。
  List<DocumentRef> get sortedChapters {
    final List<DocumentRef> list = List.of(chapters);
    list.sort((DocumentRef a, DocumentRef b) => a.order.compareTo(b.order));
    return list;
  }
}
