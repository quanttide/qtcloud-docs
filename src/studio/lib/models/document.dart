# 文档模型
#
# 文档是文档工程平台的最小管理单位。结构从实际文档工程语境中长出：
#   id     文档唯一标识（UUID）
#   name   slug（取自文件名，如 feishu-pull）
#   title  文档标题
#   type   文档类型（如：意图、章程、手册、教程）
#   status 生命周期状态（骨架 / 待完善 / 可发布 / 已上线）
#   content 文档内容（Markdown，未来可扩展为结构化）
#   path   文档在仓库/目录中的相对路径
# 与 docs/dev-guide/index.md（文档管理器）的状态机对齐。

class Document {
  const Document({
    required this.id,
    required this.name,
    required this.title,
    required this.type,
    required this.status,
    required this.content,
    this.path = '',
  });

  final String id;
  final String name;
  final String title;
  final String type;
  final String status;
  final String content;
  final String path;

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] as String,
      name: json['name'] as String,
      title: json['title'] as String,
      type: json['type'] as String? ?? '',
      status: json['status'] as String? ?? '骨架',
      content: json['content'] as String? ?? '',
      path: json['path'] as String? ?? '',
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
    };
  }
}
