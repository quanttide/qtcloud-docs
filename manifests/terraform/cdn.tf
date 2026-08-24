# =============================================================================
# Studio CDN + DNS（studio.docs.cloud.quanttide.com）
#
# 链路：OSS 静态网站桶（studio.tf，public-read）→ CDN 加速（直连回源）
#   → CNAME 接入（云解析）→ 用户浏览器
#
# 说明：
#   - 桶为 public-read（当前账号可关闭 BlockPublicAccess 后设公共读，
#     与 qtcloud-org / qtcloud-execute 一致），CDN 直接回源，无需私有回源鉴权。
#   - 证书：studio.docs.cloud.quanttide.com 为 4 级域，泛域名证书
#     *.quanttide.com / *.cloud.quanttide.com 均不覆盖（通配符只匹配一级）。
#     须用 acme.sh 签发单域名证书（参考 qtcloud-agent cdn.tf 注释：
#     agent.cloud.quanttide.com 即用单域名证书）；terraform 不管理证书内容，
#     未配置前域名仅 HTTP 可用。
#   - 前置：quanttide.com 已完成 ICP 备案（delib.cloud.quanttide.com 已上线）。
# =============================================================================

resource "alicloud_cdn_domain_new" "studio" {
  domain_name = "studio.docs.cloud.quanttide.com"
  cdn_type    = "web"

  # 源站：OSS 静态网站桶（qtcloud-docs-studio——上传目标一致）
  sources {
    content  = "qtcloud-docs-studio.oss-cn-hangzhou.aliyuncs.com"
    type     = "oss"
    port     = 80
    priority = 20
  }

  # HTTPS 证书：acme.sh 签发的单域名证书（4 级域，泛域名证书不覆盖），
  # 90 天自动续期；terraform 不管理证书内容（避免私钥入库）。
  # certificate_config {
  #   cert_type              = "upload"
  #   server_certificate     = "<PEM 公钥，acme.sh 签发>"
  #   private_key            = "<PEM 私钥>"
  #   server_certificate_status = "on"
  # }
}

# 强制 HTTPS：HTTP 请求 301 跳转 HTTPS
resource "alicloud_cdn_domain_config" "studio_https_force" {
  domain_name   = alicloud_cdn_domain_new.studio.domain_name
  function_name = "https_force"
  function_args {
    arg_name  = "enable"
    arg_value = "on"
  }
}

# SPA 回退改写：Flutter Web 采用 Path URL 策略（无 #），直接访问/刷新
# 子路由时回源 OSS 会 404，统一改写为 /index.html；真实产物保持原样回源。
resource "alicloud_cdn_domain_config" "studio_spa_fallback" {
  domain_name   = alicloud_cdn_domain_new.studio.domain_name
  function_name = "back_to_origin_url_rewrite"
  function_args {
    arg_name  = "source_url"
    arg_value = "^/(?!index\\.html$|main\\.dart\\.js$|flutter\\.js$|flutter_bootstrap\\.js$|flutter_service_worker\\.js$|manifest\\.json$|version\\.json$|favicon\\.png$|assets/|icons/|canvaskit/).*"
  }
  function_args {
    arg_name  = "target_url"
    arg_value = "/index.html"
  }
  function_args {
    arg_name  = "flag"
    arg_value = "break"
  }
}

# DNS：studio.docs.cloud.quanttide.com CNAME 接入
resource "alicloud_alidns_record" "studio" {
  domain_name = "quanttide.com"
  rr          = "studio.docs.cloud"
  type        = "CNAME"
  value       = alicloud_cdn_domain_new.studio.cname
  ttl         = 600
}
