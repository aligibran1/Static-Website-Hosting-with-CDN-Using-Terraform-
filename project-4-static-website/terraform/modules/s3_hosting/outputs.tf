output "bucket_name" {
  value = aws_s3_bucket.main.id
}

output "bucket_arn" {
  value = aws_s3_bucket.main.arn
}

output "bucket_domain_name" {
  value = aws_s3_bucket.main.bucket_regional_domain_name
}

output "website_endpoint" {
  value = aws_s3_bucket.main.website_endpoint
}

output "logging_bucket_name" {
  value = var.enable_logging ? aws_s3_bucket.logging[0].id : null
}

output "oai_id" {
  value = aws_cloudfront_origin_access_identity.main.id
}
