# qtcloud-docs

量潮文档工程云。

## 结构

```
qtcloud-docs/
├── src/studio/        # 文档管理器（Flutter）
├── src/cli/           # 文档工程命令行（Rust）：docs 审计与 format 格式状态
├── assets/skills/     # 随命令与平台发布的 agent skill（docs-format）
├── docs/              # 应用层开发指南（reader / editor）
├── manifests/         # OSS/CDN 基础设施
└── .github/workflows/ # ci 与 studio 部署
