// 文档模型
//
// 文档是文档工程平台的最小管理单位，也是文档集（DocumentSet）的一个章节。
// 结构从实际文档工程语境中长出：
//   id       文档唯一标识（UUID）
//   name     slug（取自文件名，如 feishu-pull）
//   title    文档标题
//   type     文档类型（如：意图、章程、手册、教程）
//   status   生命周期状态（骨架 / 待完善 / 可发布 / 已上线）
//   content  文档内容（Markdown，未来可扩展为结构化）
//   path     文档在仓库/目录中的相对路径
//   docsetId 归属文档集（书级），null/'' 表示未归集
//   order    章节序号（文档集内顺序，1 起）
// 与 docs/dev-guide/index.md（文档管理器）的状态机对齐。

class Document {
  const Document({
    required this.id,
    required this.name,
    required this.title,
    required this.type,
    required this.status,
    required this.content,
    this.path = '',
    this.docsetId = '',
    this.order = 0,
  });

  final String id;
  final String name;
  final String title;
  final String type;
  final String status;
  final String content;
  final String path;
  final String docsetId;
  final int order;

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      title: json['title'] as String? ?? '',
      type: json['type'] as String? ?? '',
      status: json['status'] as String? ?? '骨架',
      content: json['content'] as String? ?? '',
      path: json['path'] as String? ?? '',
      docsetId: json['docsetId'] as String? ?? '',
      order: (json['order'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'title': title,
      'type': type,
      'status': status,
      'content': content,
      'path': path,
      'docsetId': docsetId,
      'order': order,
    };
  }

  Document copyWith({
    String? name,
    String? title,
    String? type,
    String? status,
    String? content,
    String? path,
    String? docsetId,
    int? order,
  }) {
    return Document(
      id: id,
      name: name ?? this.name,
      title: title ?? this.title,
      type: type ?? this.type,
      status: status ?? this.status,
      content: content ?? this.content,
      path: path ?? this.path,
      docsetId: docsetId ?? this.docsetId,
      order: order ?? this.order,
    );
  }
}
