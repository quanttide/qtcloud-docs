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
