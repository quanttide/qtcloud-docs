# studio 客户端发布分发桶（IaC）
#
# 桶 qtcloud-docs-studio：命名对齐站点规范 {repo}-{type}（如 qtcloud-org-studio / qtcloud-delib-studio）。
# 产物：Flutter Web 版文档管理器（index.html + flutter_bootstrap.js）。
# 静态网站托管：Web 版作为默认首页。
# 部署流水线：.github/workflows/deploy-studio.yml（studio/* tag 触发 → flutter build → ossutil cp → 刷新 CDN）。
#
# 已踩坑处理（参考 qtcloud-data 2026-08-08 / qtcloud-execute 2026-08-12 记录）：
# 新桶默认开启【桶级 BlockPublicAccess】，会屏蔽 public-read（Put public bucket acl is not allowed），
# 需先经 alicloud_oss_bucket_public_access_block 显式关闭，再设 public-read，
# 否则静态站点直连 / CDN 回源返回 403 AccessDenied。

resource "alicloud_oss_bucket" "studio" {
  bucket = "qtcloud-docs-studio"

  # 静态网站托管（Web 版入口 index.html）
  website {
    index_document = "index.html"
    error_document = "404.html"
  }
}

# 关闭桶级 BlockPublicAccess（新桶默认开启，会拒绝 public-read ACL）
resource "alicloud_oss_bucket_public_access_block" "studio" {
  bucket              = alicloud_oss_bucket.studio.bucket
  block_public_access = false
}

# 公共读：客户端分发下载；如后续接入 CDN 回源鉴权可改回 private
resource "alicloud_oss_bucket_acl" "studio" {
  bucket = alicloud_oss_bucket.studio.bucket
  acl    = "public-read"
}
