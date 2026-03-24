variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "project_name" {
  type    = string
  default = "static-website"
}

variable "environment" {
  type    = string
  default = "prod"
}

variable "domain_name" {
  description = "Domain name (must be registered in Route53)"
  type        = string
}

variable "s3_bucket_name" {
  description = "S3 bucket name (must be globally unique)"
  type        = string
}

variable "cloudfront_enabled" {
  type    = bool
  default = true
}

variable "cloudfront_price_class" {
  type    = string
  default = "PriceClass_100"
}

variable "website_index_document" {
  type    = string
  default = "index.html"
}

variable "website_error_document" {
  type    = string
  default = "404.html"
}

variable "enable_https" {
  description = "Enable HTTPS with ACM certificate"
  type        = bool
  default     = true
}

variable "cache_default_ttl" {
  description = "CloudFront default TTL in seconds"
  type        = number
  default     = 3600
}

variable "cache_max_ttl" {
  description = "CloudFront max TTL in seconds"
  type        = number
  default     = 86400
}

variable "enable_logging" {
  description = "Enable CloudFront and S3 access logging"
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "S3 access log retention in days"
  type        = number
  default     = 30
}
