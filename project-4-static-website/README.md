# Static Website Hosting with CDN on AWS

A production-ready static website hosting solution using S3, CloudFront, and Route53 for global distribution and secure access.

## Architecture Overview

```
User
  ↓
Route53 (DNS)
  ↓
CloudFront (CDN - Global Edge Locations)
  ↓
S3 (Origin - Static Files)
```

## Key Features

### Global Distribution
- CloudFront CDN with edge locations worldwide
- Sub-100ms latency for users globally
- Automatic caching and compression

### Security
- HTTPS/TLS encryption enforced
- S3 bucket private (no public access)
- CloudFront Origin Access Identity (OAI)
- No direct S3 public access

### Performance
- CloudFront caching (default 1 hour, max 24 hours)
- Automatic gzip compression
- Edge location optimization

### Cost Efficient
- S3 storage: ~$0.023/GB/month
- CloudFront: ~$0.085/GB/month
- Route53: ~$0.50/month
- Total: ~$5-20/month for small sites

### Easy Management
- Terraform infrastructure-as-code
- Single domain name
- Version control for website updates
- Automated SSL/TLS certificates

## Folder Structure

```
project-4-static-website/
├── terraform/
│   ├── provider.tf
│   ├── variables.tf
│   ├── main.tf
│   ├── outputs.tf
│   ├── terraform.tfvars.example
│   └── modules/
│       ├── s3_hosting/
│       │   ├── main.tf
│       │   ├── variables.tf
│       │   ├── outputs.tf
│       │   ├── sample_index.html
│       │   └── sample_404.html
│       ├── cloudfront/
│       │   ├── main.tf
│       │   ├── variables.tf
│       │   └── outputs.tf
│       └── route53/
│           ├── main.tf
│           ├── variables.tf
│           └── outputs.tf
└── README.md
```

## Prerequisites

1. **Terraform** >= 1.0
2. **AWS Account** with IAM permissions
3. **AWS CLI** configured
4. **Domain registered in Route53** (existing hosted zone)

## Deployment Instructions

### Step 1: Register Domain in Route53
```bash
# Your domain must be registered in Route53
# If not, register it through AWS Route53
aws route53 list-hosted-zones
```

### Step 2: Clone Repository
```bash
git clone <your-repo-url>
cd project-4-static-website/terraform
```

### Step 3: Prepare Variables
```bash
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars

# Update:
# - domain_name = "yourdomain.com"
# - s3_bucket_name = "unique-bucket-name-12345"
```

### Step 4: Initialize Terraform
```bash
terraform init
```

### Step 5: Plan
```bash
terraform plan
```

### Step 6: Deploy
```bash
terraform apply
```

### Step 7: Access Website
```bash
# Get the website URL
terraform output website_url

# Visit in browser:
https://yourdomain.com
```

## Uploading Content

### Via AWS CLI
```bash
# Upload single file
aws s3 cp index.html s3://your-bucket-name/

# Upload entire folder
aws s3 cp ./public s3://your-bucket-name/ --recursive

# Upload with cache settings
aws s3 cp index.html s3://your-bucket-name/ \
  --metadata cache-control='max-age=3600'
```

### Via S3 Console
1. Open AWS S3 console
2. Select your bucket
3. Upload HTML, CSS, JS files
4. CloudFront automatically caches them

### Via Terraform
Update `s3_hosting/main.tf` to add more files:
```hcl
resource "aws_s3_object" "styles" {
  bucket       = aws_s3_bucket.main.id
  key          = "styles.css"
  source       = "./styles.css"
  content_type = "text/css"
}
```

## Invalidating CloudFront Cache

When you update files, invalidate the cache:

```bash
# Invalidate entire distribution
aws cloudfront create-invalidation \
  --distribution-id YOUR_DISTRIBUTION_ID \
  --paths "/*"

# Invalidate specific files
aws cloudfront create-invalidation \
  --distribution-id YOUR_DISTRIBUTION_ID \
  --paths "/index.html" "/css/*"
```

Or via Terraform:
```hcl
resource "aws_cloudfront_invalidation" "main" {
  distribution_id = aws_cloudfront_distribution.main.id
  paths           = ["/index.html", "/css/*"]
}
```

## Cost Optimization

### Reduce Costs
1. **Compress assets:** Gzip CSS, JS, HTML
2. **Minify code:** Reduce file sizes
3. **Use PriceClass_100:** US, Europe, Asia only
4. **Set aggressive caching:** max_ttl = 31536000 (1 year)
5. **Serve images optimized:** Use WebP format

### Cost Breakdown (Example)
- 100GB/month traffic
- 50 countries
- Average response: 100KB

**Monthly:**
- S3: $0.50 (1GB storage)
- CloudFront: $8.50 (100GB @ $0.085)
- Route53: $0.50 (DNS)
- **Total: $9.50/month**

## Performance Tuning

### CloudFront Cache Settings
```hcl
# Index documents
cache_default_ttl = 3600    # 1 hour
cache_max_ttl     = 86400   # 24 hours

# Static assets (CSS, JS)
cache_default_ttl = 31536000  # 1 year
cache_max_ttl     = 31536000  # 1 year

# HTML pages (change frequently)
cache_default_ttl = 300      # 5 minutes
cache_max_ttl     = 86400    # 24 hours
```

### S3 Access Logs
Enable logging to analyze traffic:
```bash
aws logs tail /aws/s3/project-name --follow
```

## SSL/TLS Certificate

CloudFront uses AWS default certificate:
- Domain: `yourdomain.com` and `www.yourdomain.com`
- Auto-renewed by AWS
- HTTPS enforced

### Custom SSL Certificate
```hcl
viewer_certificate {
  acm_certificate_arn            = aws_acm_certificate.main.arn
  ssl_support_method             = "sni-only"
  minimum_protocol_version       = "TLSv1.2_2021"
  cloudfront_default_certificate = false
}
```

## DNS Configuration

### CNAME Record (If not using Route53)
```
Name:   www.example.com
Type:   CNAME
Value:  d123.cloudfront.net
```

### A Record (Root Domain via Route53)
```hcl
resource "aws_route53_record" "main" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "example.com"
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.main.domain_name
    zone_id                = "Z2FDTNDATAQYW2"  # CloudFront zone
    evaluate_target_health = false
  }
}
```

## Monitoring

### CloudWatch Metrics
```bash
# View CloudFront metrics
aws cloudwatch get-metric-statistics \
  --namespace AWS/CloudFront \
  --metric-name Requests \
  --dimensions Name=DistributionId,Value=YOUR_ID
```

### View Logs
```bash
# S3 Access Logs
aws s3 ls s3://your-bucket-name-logs/s3-access-logs/

# CloudFront Logs (if enabled)
aws s3 ls s3://your-bucket-name-logs/cloudfront-logs/
```

## Troubleshooting

### Page returns 404
1. Check file exists in S3: `aws s3 ls s3://bucket-name/`
2. Verify CloudFront has cached: Check edge locations
3. Invalidate cache: `aws cloudfront create-invalidation`

### HTTPS not working
1. Ensure CloudFront uses ACM certificate
2. Check certificate status is ISSUED
3. Verify Route53 A record points to CloudFront

### Slow performance
1. Check CloudFront metrics
2. Verify cache hit ratio (should be >90%)
3. Check file sizes - consider compression
4. Enable caching headers in S3

## Advanced Features

### Add API Endpoint
```hcl
origin {
  domain_name = "api.example.com"
  origin_id   = "APIOrigin"
}

cache_behavior {
  path_pattern     = "/api/*"
  target_origin_id = "APIOrigin"
  ...
}
```

### Add Web Application Firewall (WAF)
```hcl
web_acl_id = aws_wafv2_web_acl.main.arn
```

### Add Authentication
Use CloudFront Lambda@Edge for auth:
```hcl
lambda_function_association {
  event_type   = "viewer-request"
  lambda_arn   = aws_lambda_function.auth.qualified_arn
}
```

## Cleanup

```bash
# Delete all resources
terraform destroy

# Confirm deletion
# Type 'yes'

# S3 bucket will be deleted (must be empty)
```

## Next Steps

1. **Add analytics:** Google Analytics or Amplitude
2. **Add security:** WAF, DDoS protection
3. **Add API:** Lambda + API Gateway
4. **Add CI/CD:** GitHub Actions or CodePipeline
5. **Add forms:** Lambda + SES for emails

---

**Version:** 1.0  
**Real-World Use Case:** Small business, blogs, portfolios, documentation sites  
**Typical Users:** Freelancers, agencies, startups  
**Ease of Sale:** ⭐⭐⭐⭐⭐ (Easy to explain to clients)
