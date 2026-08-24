output "studio_bucket" {
  description = "studio 客户端静态网站桶（部署产物见 .github/workflows/deploy-studio.yml）"
  value       = alicloud_oss_bucket.studio.bucket
}

output "bucket_domain" {
  description = "OSS 桶访问域名（CDN 回源地址）"
  value       = format("%s.%s", alicloud_oss_bucket.studio.bucket, alicloud_oss_bucket.studio.extranet_endpoint)
}

output "cdn_domain" {
  description = "CDN 加速域名"
  value       = alicloud_cdn_domain_new.studio.domain_name
}

output "cdn_cname" {
  description = "CDN CNAME，需在 DNS 中配置指向（由 cdn.tf 的 alicloud_alidns_record 自动配置）"
  value       = alicloud_cdn_domain_new.studio.cname
}
