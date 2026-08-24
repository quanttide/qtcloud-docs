# CHANGELOG

所有显著变更都将记录在此文件中。

格式基于 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.0.0/)。

---

## [Unreleased]

### Added
- 初始化 studio 模块（Flutter 客户端，量潮文档工程云入口）
- 文档管理器：文档清单（type/status 元信息 + Chip），详情右侧弹窗（Markdown 渲染）
- 文档模型 Document（id / name / title / type / status / content / path）
- 前后端解耦：内置文档标本（assets/data/*.json），离线可用（DocumentStore 抽象 + AssetDocumentStore）
- 服务端对接骨架保留：DocumentApi（预留 GET /documents）
- 认证服务骨架保留：AuthService（qtcloud-auth 登录，恢复服务端 API 后接入登录门禁）

### Changed
- **按 doc/index.md 实施 studio 模块设计**（文档集 → 章节目录 → 阅读器 → 编辑 → 保存生效）：
  - 文档模型对齐：Document 增加 docsetId/order；新增 DocumentSet（书级：id/title/type/status/chapters[DocumentRef]），JSON 序列化
  - 新增仓储层 DocumentRepository（DDD 接口 + 实现）：LocalDocumentRepository（内置标本 assets/data/docsets|documents + 本地持久化覆盖层原子写）、InMemoryDocumentRepository（测试注入）
  - 新增 states：DocumentSetListCubit（文档集列表）+ DocumentSetCubit（章节目录/当前章节/阅读编辑模式/保存）
  - 新增 views：TocView（章节目录——桌面左栏/手机抽屉）、ReaderView（Markdown 只读 + 上一章/下一章）、EditorView（Markdown 编辑 + 保存/取消回调）
  - 重写列表页 DocumentSetListScreen（GridView 网格卡片：手机 2 列/平板 3 列/桌面 4 列自适应，title+type+status 徽标，下拉刷新）
  - 新增文档集页 DocumentSetScreen（单页分栏：桌面左 TOC 右内容/手机 TOC 抽屉，AppBar 模式切换编辑/保存）
  - main.dart 接线：BlocProvider + 仓储注入（替换旧 AuthGate/MainShell）
  - 删除旧代码：services/（document_store/document_api/auth_service）、document_list/document_detail/login_screen
  - 种子标本重组：assets/data/docsets/*.json（文档集）+ assets/data/documents/*.json（章节）
