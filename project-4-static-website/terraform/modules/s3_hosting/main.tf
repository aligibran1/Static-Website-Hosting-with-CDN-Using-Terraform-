resource "aws_s3_bucket" "main" {
  bucket = var.s3_bucket_name

  tags = {
    Name = "${var.project_name}-website"
  }
}

resource "aws_s3_bucket_public_access_block" "main" {
  bucket = aws_s3_bucket.main.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "main" {
  bucket = aws_s3_bucket.main.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "main" {
  bucket = aws_s3_bucket.main.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_website_configuration" "main" {
  bucket = aws_s3_bucket.main.id

  index_document {
    suffix = var.website_index_document
  }

  error_document {
    key = var.website_error_document
  }
}

resource "aws_s3_bucket" "logging" {
  count  = var.enable_logging ? 1 : 0
  bucket = "${var.s3_bucket_name}-logs"

  tags = {
    Name = "${var.project_name}-logs"
  }
}

resource "aws_s3_bucket_public_access_block" "logging" {
  count  = var.enable_logging ? 1 : 0
  bucket = aws_s3_bucket.logging[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_logging" "main" {
  count          = var.enable_logging ? 1 : 0
  bucket         = aws_s3_bucket.main.id
  target_bucket  = aws_s3_bucket.logging[0].id
  target_prefix  = "s3-access-logs/"
}

resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.main.id
  key          = "index.html"
  content_type = "text/html"
  source       = "${path.module}/sample_index.html"
  etag         = filemd5("${path.module}/sample_index.html")

  tags = {
    Name = "index.html"
  }
}

resource "aws_s3_object" "error" {
  bucket       = aws_s3_bucket.main.id
  key          = "404.html"
  content_type = "text/html"
  source       = "${path.module}/sample_404.html"
  etag         = filemd5("${path.module}/sample_404.html")

  tags = {
    Name = "404.html"
  }
}

resource "aws_s3_bucket_policy" "cloudfront" {
  bucket = aws_s3_bucket.main.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CloudFrontAccess"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::cloudfront:user/CloudFront Origin Access Identity/${aws_cloudfront_origin_access_identity.main.id}"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.main.arn}/*"
      }
    ]
  })

  depends_on = [aws_s3_bucket_public_access_block.main]
}

resource "aws_cloudfront_origin_access_identity" "main" {
  comment = "${var.project_name}-oai"
}
