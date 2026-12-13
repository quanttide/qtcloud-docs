# qtcloud-docs

量潮文档工程云（qtcloud-docs）是**文档工程平台**，承接“文档源 → 读者”链路，三条能力：

1. **格式转化**：把 docx、markdown、飞书等异构源归一化到标准中间格式（进）。
2. **规范显性化**：把写作/发布规范整理成显性、可复用、可校验的规则（准）。
3. **发布 MyST**：把合格内容构建成站点并部署到 OSS/CDN（出）。

> 意图主稿见 `quanttide-intention-of-document-engineering` 的 `index.md`。

## 结构

```
qtcloud-docs/
├── README.md          # 本文件：项目定位、结构、边界
├── CONTRIBUTING.md    # 协作与开发纪律
├── AGENTS.md          # agent 操作指引：命令与文档地图
├── src/studio/        # 文档管理器（Flutter）
├── src/cli/           # 文档工程命令行（Rust）：docs 审计与 format 格式状态
├── assets/skills/     # 随命令与平台发布的 agent skill（qtcloud-docs-format）
├── docs/README.md     # 用户指南
├── manifests/         # OSS/CDN 基础设施
└── .github/workflows/ # ci 与 studio 部署
```

## 边界

- **与 qtdocs 的分工**：`qtdocs`（`docs.quanttide.com`）是前台/访问层，负责导航与入口；qtcloud-docs 是后台/工程层，负责转化、规范、发布。qtcloud-docs 不与 qtdocs 抢前台。
- **与 toolkit 的分工**：qtcloud-docs 是平台/编排层；`quanttide-docs-toolkit` 是底层数据模型与转换实现。qtcloud-docs 复用 toolkit 能力，不另起一套结构。

## 贡献

开发流程、提交规范与落地纪律见 [CONTRIBUTING.md](CONTRIBUTING.md)。
