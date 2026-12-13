# AGENTS.md - qtcloud-docs

面向在本仓库工作的 AI agent 的入口。本文件只给 agent 需要的**操作信息与文档地图**；项目定位、结构、边界以 [README.md](README.md) 为准，协作与开发纪律以 [CONTRIBUTING.md](CONTRIBUTING.md) 为准，二者不复述。

## 文档地图

| 主题 | 位置 |
|------|------|
| 项目定位 / 结构 / 边界 | [README.md](README.md) |
| 提交 / 文档 / 落地 / 复用纪律 | [CONTRIBUTING.md](CONTRIBUTING.md) |
| CLI 子域指令 | [src/cli/AGENTS.md](src/cli/AGENTS.md) |
| 用户指南 | [docs/user-guide/](docs/user-guide/) |
| 意图主稿 | 外部仓库 `quanttide-intention-of-document-engineering` 的 `index.md` |

## 操作命令

两个活跃子工程，命令各自独立。

### src/cli（Rust，文档工程命令行）

```bash
cd src/cli
cargo fmt --check
cargo clippy --all-targets -- -D warnings
cargo test
```

改口径先改契约 `src/cli/src/docs/default-contract.toml`，阈值不进代码。CI 见 `.github/workflows/ci.yml`。

### src/studio（Flutter，文档管理器）

```bash
cd src/studio
flutter pub get
flutter run                   # 本地运行
flutter test                  # 测试
flutter build web --release   # 发布构建
```

发布：推送 `studio/*` tag 触发 `.github/workflows/deploy-studio.yml`（Flutter Web → OSS → CDN）。

## 硬约束

- 本仓库是后台/工程层，负责转化、规范、发布；前台导航/入口归 `qtdocs`，不要在此重做前台。
- 复用 `quanttide-docs-toolkit` 的数据模型与转换能力，不另起一套结构。
- 发布管线是生产关键路径，保持独立稳定，不被转化/编辑功能拖累。
- 先以真实端到端用例跑通（飞书 → 转化 → 规范校验 → MyST 发布 → qtdocs 入口），不做空壳平台。
