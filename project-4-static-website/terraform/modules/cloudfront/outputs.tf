output "cloudfront_domain_name" {
  value = try(aws_cloudfront_distribution.main[0].domain_name, null)
}

output "distribution_id" {
  value = try(aws_cloudfront_distribution.main[0].id, null)
}

output "distribution_arn" {
  value = try(aws_cloudfront_distribution.main[0].arn, null)
}
