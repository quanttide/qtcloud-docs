# 贡献指南 - qtcloud-docs

qtcloud-docs 的协作与开发纪律。项目定位、结构与边界见 [README.md](README.md)。

## 提交规范

- 提交信息使用 `type(scope): 描述` 格式，例如 `docs(reader): 补充搜索能力`、`feat(convert): 支持飞书导入`。
- `type` 常用：`feat`、`fix`、`docs`、`refactor`、`chore`、`test`。
- 一次提交聚焦一个变更，避免把无关改动混在一起。

## 文档纪律

- 需求与意图先记录，再动手实现。定位、边界、取舍落到 README / CONTRIBUTING 对应文档。
- 涉及平台定位、边界、意图的变更，同步到 `quanttide-intention-of-document-engineering` 的意图主稿。

## 落地纪律

- 不做空壳平台：先以一个真实端到端用例跑通，再逐步扩展。
- 首个用例目标：飞书 → 导出/转化 → 规范校验 → MyST 发布 → qtdocs 入口。
- 发布管线是生产关键路径，保持独立稳定，不被转化/编辑功能拖累。

## 复用纪律

- 优先复用成熟组件/方案（文档渲染、Markdown/MyST 编辑器），不从零自研渲染或编辑内核。
- 复用 `quanttide-docs-toolkit` 的数据模型与转换能力，避免重复造轮子。

## 发布流程

参见 [数据结构工具箱 AGENTS.md](https://github.com/quanttide/quanttide-data-toolkit/blob/main/AGENTS.md) 的发布流程。
