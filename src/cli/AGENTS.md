# AGENTS（qtcloud-docs · src/cli）

面向在 CLI 内工作的 agent 的指令。上级纪律见应用 [CONTRIBUTING.md](../../CONTRIBUTING.md)。

## 本 scope 是什么

文档工程命令行工具（Rust clap）：把判断文档形状的规则固化成命令，契约是显性的 TOML 文件。

## 结构

```
src/cli/
├── src/docs/            # 七层审计：表格、列表、密度、加粗、分割线、front matter、日志
├── src/core/            # 跨命令共享：契约加载、退出码、路径
├── docs/                # 用户指南、开发指南、接口参考（myst）
└── skills/              # 已迁至应用根 assets/skills/
```

## 纪律

- 改口径先改契约（`src/docs/default-contract.toml`），阈值不进代码。
- 一条检查要能回答「改哪一行、改成什么」；只能统计不算检查。
- 新增或修改命令，三套文档一起改：`docs/user-guide/`、`docs/dev-guide/`、`docs/api-reference/`，新文件加进 `docs/myst.yml` 导航。
- 提交前跑 `cargo fmt --check`、`cargo clippy --all-targets -- -D warnings`、`cargo test`，与 CI 同一套。
