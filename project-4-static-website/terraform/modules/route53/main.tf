# Route53 domain must already be registered in AWS

data "aws_route53_zone" "main" {
  name = var.domain_name
  private_zone = false
}

resource "aws_route53_record" "cloudfront" {
  count   = var.cloudfront_enabled ? 1 : 0
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = var.cloudfront_domain_name
    zone_id                = "Z2FDTNDATAQYW2"  # CloudFront zone ID
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "s3" {
  count   = var.cloudfront_enabled ? 0 : 1
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = var.s3_website_endpoint
    zone_id                = data.aws_route53_zone.main.zone_id
    evaluate_target_health = false
  }
}
