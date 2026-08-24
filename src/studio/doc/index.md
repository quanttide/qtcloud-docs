# qtcloud-docs studio 模块设计

> 更新：2026-08-23
> 用户旅程：文档列表 → 点开 = 阅读器 → 编辑模式 = 编辑器 → 保存生效

## 用户旅程

```
文档集列表（DocumentSetListScreen）
  ↓ 点击文档集
章节目录（TOC——DocumentSetScreen）
  ↓ 点击章节
阅读器（ReaderView——默认模式）
  ↓ 切换编辑
编辑器（EditorView——编辑模式）
  ↓ 保存
持久化生效（Repository 写入 → 目录/阅读器同步）
```

## 模块结构

```
lib/
├── models/
│   ├── document_set.dart    # DocumentSet（文档集=书级：id/title/type/status/chapters）
│   └── document.dart        # Document（单篇：id/name/title/type/status/content/path + docsetId/order）
├── repositories/
│   └── document_repository.dart  # 文档仓储（DDD——接口 + 本地文件/API 实现）
├── states/
│   ├── document_set_list_cubit.dart  # 文档集列表（加载/刷新）
│   ├── document_set_cubit.dart       # 当前文档集（章节目录 + 章节导航）
│   └── document_cubit.dart           # 当前章节（阅读/编辑模式 + 内容 + 保存）
├── views/
│   ├── toc_view.dart             # 章节目录（文档集内章节导航）
│   ├── reader_view.dart          # 阅读器（markdown 渲染——只读 + 上一章/下一章）
│   └── editor_view.dart          # 编辑器（markdown 编辑——可写）
└── screens/
    ├── document_set_list_screen.dart # 文档集列表页
    ├── document_set_screen.dart      # 文档集页（章节目录 TOC）
    └── document_screen.dart          # 章节页壳（阅读 ↔ 编辑切换）
```

## models

```
DocumentSet（文档集=书级）
├── id（UUID）
├── title（标题）
├── type（手册/教程/意图…）
├── status（骨架/待完善/可发布/已上线）
└── chapters: [DocumentRef]      # 章节目录（顺序）

Document（单篇=章节级）
├── id / name / title / type / status / content（Markdown）/ path
├── docsetId（归属文档集）
└── order（章节序号）
```

- 与 docs/dev-guide/index.md 状态机对齐
- JSON 序列化（toJson/fromJson）

## repositories（DDD）

```
DocumentRepository（抽象）
├── loadDocumentSets() → List<DocumentSet>   # 文档集列表
├── loadDocumentSet(id) → DocumentSet        # 文档集（含章节目录）
├── loadDocument(docsetId, docId) → Document # 单篇
├── saveDocument(Document) → void            # 保存（编辑后生效）
└── （未来：创建/删除）

实现：
├── LocalDocumentRepository    # 本地文件（种子/本地数据——独立数据层）
└── ApiDocumentRepository      # 服务端 API（qtcloud-docs provider）
```

- 领域层依赖接口，不依赖实现
- 测试注入内存实现

## states（Bloc Cubit）

```
DocumentSetListCubit
├── load()                    # 加载文档集列表
└── state: { docsets, loading, error }

DocumentSetCubit（当前文档集）
├── load(id)                  # 加载文档集（章节目录）
└── state: { docset, chapters, loading, error }

DocumentCubit（当前章节）
├── load(docsetId, docId)     # 加载章节内容
├── enterEdit()               # 阅读 → 编辑模式
├── exitEdit()                # 编辑 → 阅读（未保存修改丢弃/确认）
├── updateContent(text)       # 编辑中内容更新（草稿状态）
├── save()                    # 保存生效（Repository 持久化 → 回阅读模式）
└── state: { document, mode(reading/editing), isSaving, error }
```

- 模式状态：**reading（默认）/ editing**——阅读器与编辑器切换由 Cubit 驱动
- 保存成功 → 回到 reading + 内容更新

## views

```
TocView（章节目录）
├── 输入：DocumentSet（chapters）
├── 章节列表（order + title + status）
└── 点击 → 打开章节（DocumentScreen）

ReaderView（阅读器）
├── 输入：Document（content）
├── Markdown 渲染（只读）
├── 顶部操作：切换编辑按钮
└── 底部：上一章 / 下一章（章节目录导航）

EditorView（编辑器）
├── 输入：Document + 编辑中内容（onChanged 回调）
├── Markdown 编辑（TextField/编辑器）
└── 操作：保存 / 取消（回调给 Cubit）
```

## screens

```
DocumentSetListScreen
├── 文档集列表（title/type/status）
├── 空状态 / 加载 / 错误
└── 点击 → 跳转 DocumentSetScreen(id)

DocumentSetScreen（章节目录）
├── AppBar：文档集标题
├── TocView（章节列表）
└── 点击章节 → DocumentScreen(docsetId, docId)

DocumentScreen（壳——阅读 ↔ 编辑）
├── AppBar：标题 + 模式切换按钮（编辑/保存）
├── mode == reading → ReaderView
├── mode == editing → EditorView
└── 依赖 DocumentCubit
```

## 保存生效链路

```
EditorView 输入 → DocumentCubit.updateContent（草稿）
    → 用户点保存 → DocumentCubit.save()
    → DocumentRepository.saveDocument（持久化）
    → 成功：mode → reading + 内容生效
    → 章节目录（DocumentSetCubit）下次加载看到新内容
```

## 实施顺序

1. models（DocumentSet + Document 对齐）
2. repositories（document_repository——接口 + 本地实现）
3. states（DocumentSetListCubit + DocumentSetCubit + DocumentCubit——模式切换核心）
4. views（TocView + ReaderView markdown 渲染 + EditorView）
5. screens（文档集列表 + 章节目录 + 章节壳）
6. 测试（模型/仓储/Cubit/组件）+ 全绿

## 验收

- [ ] 用户旅程完整：文档集 → 章节目录 → 阅读器 → 编辑 → 保存生效
- [ ] 模式切换：阅读/编辑（Cubit 驱动，保存后回阅读）
- [ ] analyze 零问题 + 全测试绿 + build web
