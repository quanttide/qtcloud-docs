# 量潮文档云客户端（studio）

量潮文档云（qtcloud-docs）的桌面/Web 客户端，承载文档管理器（Document Manager）。

## 定位

studio 面向文档作者与维护者，是 qtcloud-docs 文档工程平台的前端承载，对应文档管理器与编辑器能力：

- **文档管理器**：文档清单、状态跟踪（骨架→待完善→可发布→已上线）、元数据与入口聚合。
- **编辑器**：面向作者的文档创作与维护（骨架，待逐步接入源格式转化与规范校验）。

阅读能力（阅读器）在前台 `qtdocs`（`docs.quanttide.com`）与 studio 的文档详情页提供。

> 平台定位与边界见仓库根 [README.md](../../README.md)；开发纪律见 [CONTRIBUTING.md](../../CONTRIBUTING.md)。

## 结构

```
src/studio/
├── pubspec.yaml
├── lib/
│   ├── main.dart          # 入口
│   ├── models/            # 文档模型
│   ├── services/          # 数据源抽象 / 服务端 API / 认证
│   ├── screens/           # 文档清单 / 详情 / 登录
│   └── widgets/
├── assets/data/           # 文档标本（内置，离线可用）
└── test/
```

## 运行

需要 Flutter SDK。初始化平台目录：

```bash
cd src/studio
flutter create .   # 补齐 android/ios/linux/macos/web/windows 平台目录
flutter pub get
flutter run
```

> 当前仓库仅含 Flutter 工程核心文件（pubspec/lib/assets/test），平台脚手架未提交。

## 数据源

与 qtcloud-delib 同模式：**前后端解耦**。客户端内置文档标本（`assets/data/*.json`），
离线可用；服务端 API 代码保留为 `DocumentStore` 的另一实现，恢复 API 时切换注入即可。
