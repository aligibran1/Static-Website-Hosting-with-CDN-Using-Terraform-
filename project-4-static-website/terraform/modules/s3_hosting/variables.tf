variable "s3_bucket_name" {
  type = string
}

variable "website_index_document" {
  type = string
  default = "index.html"
}

variable "website_error_document" {
  type = string
  default = "404.html"
}

variable "enable_logging" {
  type = bool
  default = true
}

variable "log_retention_days" {
  type = number
  default = 30
}

variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}
