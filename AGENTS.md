# AGENTS.md - qtcloud-docs

量潮文档工程云（qtcloud-docs）的 AI / 协作开发指引。

## 项目定位

qtcloud-docs 是**文档工程平台**，承接「文档源 → 读者」链路，三条能力：

1. **格式转化**：把 docx、markdown、飞书等异构源归一化到标准中间格式（进）。
2. **规范显性化**：把写作/发布规范整理成显性、可复用、可校验的规则（准）。
3. **发布 MyST**：把合格内容构建成站点并部署到 OSS/CDN（出）。

> 意图主稿见 `quanttide-intention-of-document-engineering` 的 `index.md`。
> 面向读者的阅读器、面向作者的编辑器分别见 `docs/dev-guide/reader.md`、`docs/dev-guide/editor.md`。

## 项目结构

```
qtcloud-docs/
├── AGENTS.md          # 本文件：工作纪律
├── README.md
└── docs/
    └── dev-guide/     # 开发指南（reader.md / editor.md）
```

## 边界

- **与 qtdocs 的分工**：`qtdocs`（`docs.quanttide.com`）是前台/访问层，负责导航与入口；qtcloud-docs 是后台/工程层，负责转化、规范、发布。qtcloud-docs 不与 qtdocs 抢前台。
- **与 toolkit 的分工**：qtcloud-docs 是平台/编排层；`quanttide-docs-toolkit` 是底层数据模型与转换实现。qtcloud-docs 复用 toolkit 能力，不另起一套结构。

## 工作纪律

### 提交规范

- 提交信息使用 `type(scope): 描述` 格式，例如 `docs(reader): 补充搜索能力`、`feat(convert): 支持飞书导入`。
- `type` 常用：`feat`、`fix`、`docs`、`refactor`、`chore`、`test`。
- 一次提交聚焦一个变更，避免把无关改动混在一起。

### 文档纪律

- 需求与意图先记录，再动手实现。定位、边界、取舍落到 `docs/dev-guide/` 对应文档。
- 修改 reader/editor 等能力前，先更新对应 dev-guide 文档，保持文档与实现同步。
- 涉及平台定位、边界、意图的变更，同步到 `quanttide-intention-of-document-engineering` 的意图主稿。

### 落地纪律

- 不做空壳平台：先以一个真实端到端用例跑通，再逐步扩展。
- 首个用例目标：飞书 → 导出/转化 → 规范校验 → MyST 发布 → qtdocs 入口。
- 发布管线是生产关键路径，保持独立稳定，不被转化/编辑功能拖累。

### 复用纪律

- 优先复用成熟组件/方案（文档渲染、Markdown/MyST 编辑器），不从零自研渲染或编辑内核。
- 复用 `quanttide-docs-toolkit` 的数据模型与转换能力，避免重复造轮子。

## 发布流程

参见 [数据结构工具箱 AGENTS.md](https://github.com/quanttide/quanttide-data-toolkit/blob/main/AGENTS.md) 的发布流程。
