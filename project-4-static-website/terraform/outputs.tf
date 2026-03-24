output "s3_bucket_name" {
  value = module.s3_hosting.bucket_name
}

output "s3_website_endpoint" {
  value = module.s3_hosting.website_endpoint
}

output "cloudfront_domain_name" {
  value = var.cloudfront_enabled ? module.cloudfront.cloudfront_domain_name : null
}

output "cloudfront_distribution_id" {
  value = var.cloudfront_enabled ? module.cloudfront.distribution_id : null
}

output "route53_fqdn" {
  value = module.route53.record_fqdn
}

output "website_url" {
  value = "https://${var.domain_name}"
}

output "deployment_summary" {
  value = {
    domain_name       = var.domain_name
    s3_bucket         = module.s3_hosting.bucket_name
    cloudfront        = var.cloudfront_enabled ? "Enabled" : "Disabled"
    https_enabled     = var.enable_https ? "Yes" : "No"
  }
}
