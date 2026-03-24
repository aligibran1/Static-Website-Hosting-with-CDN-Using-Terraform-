variable "s3_bucket_domain" {
  type = string
}

variable "cloudfront_enabled" {
  type = bool
  default = true
}

variable "cloudfront_price_class" {
  type = string
  default = "PriceClass_100"
}

variable "cache_default_ttl" {
  type = number
}

variable "cache_max_ttl" {
  type = number
}

variable "enable_logging" {
  type = bool
  default = true
}

variable "s3_logging_bucket" {
  type = string
}

variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}
