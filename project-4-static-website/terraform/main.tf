module "s3_hosting" {
  source = "./modules/s3_hosting"

  s3_bucket_name           = var.s3_bucket_name
  website_index_document   = var.website_index_document
  website_error_document   = var.website_error_document
  enable_logging           = var.enable_logging
  log_retention_days       = var.log_retention_days
  project_name             = var.project_name
  environment              = var.environment
}

module "cloudfront" {
  source = "./modules/cloudfront"

  s3_bucket_domain         = module.s3_hosting.bucket_domain_name
  cloudfront_enabled       = var.cloudfront_enabled
  cloudfront_price_class   = var.cloudfront_price_class
  cache_default_ttl        = var.cache_default_ttl
  cache_max_ttl            = var.cache_max_ttl
  enable_logging           = var.enable_logging
  s3_logging_bucket        = module.s3_hosting.logging_bucket_name
  project_name             = var.project_name
  environment              = var.environment
}

module "route53" {
  source = "./modules/route53"

  domain_name              = var.domain_name
  cloudfront_enabled       = var.cloudfront_enabled
  cloudfront_domain_name   = var.cloudfront_enabled ? module.cloudfront.cloudfront_domain_name : null
  s3_website_endpoint      = module.s3_hosting.website_endpoint
  project_name             = var.project_name
  environment              = var.environment
}
