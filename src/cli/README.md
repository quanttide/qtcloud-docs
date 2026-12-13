# qtcloud-docs-cli

量潮文档工程命令行工具：判文档的形状。

## 命令

```bash
qtcloud-docs docs [ROOT]                 # 审一排 markdown：表格、列表、密度、加粗、分割线、front matter、日志
qtcloud-docs docs format [ROOT]          # 先数格式元素，再出同一套审计
qtcloud-docs docs format docs --json     # 数字给机器读
```

## 安装

```bash
cargo install --path .
```

## 文档

- 用户指南：`docs/user-guide/docs.md`
- 接口参考：`docs/api-reference/docs.md`
- 开发指南：`docs/dev-guide/docs/index.md`
