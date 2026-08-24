output "studio_bucket" {
  description = "studio 客户端静态网站桶（部署产物见 .github/workflows/deploy-studio.yml）"
  value       = alicloud_oss_bucket.studio.bucket
}
