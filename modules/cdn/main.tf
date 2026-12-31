terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      version               = "~> 5.0"
      configuration_aliases = [aws.virginia]
    }
  }
}

locals {
  name_prefix = "${var.project}-${var.env}"
}

# ------------------------------------------------------------------
# 1. Data Sources (ACM in us-east-1 / Route 53 Hosted Zones)
# ------------------------------------------------------------------
data "aws_acm_certificate" "front" {
  provider    = aws.virginia
  domain      = var.front_domain_name
  statuses    = ["ISSUED"]
  most_recent = true
}

data "aws_route53_zone" "front" {
  name         = var.front_domain_name
  private_zone = false
}

data "aws_route53_zone" "api" {
  name         = var.api_domain_name
  private_zone = false
}

# AWS公式のマネージドキャッシュポリシー（CachingOptimized）を取得
data "aws_cloudfront_cache_policy" "caching_optimized" {
  name = "Managed-CachingOptimized"
}

# ------------------------------------------------------------------
# 2. CloudFront OAC & Distribution
# ------------------------------------------------------------------
resource "aws_cloudfront_origin_access_control" "front" {
  name                              = "${local.name_prefix}-front-oac"
  description                       = "OAC for ${var.front_bucket_id}"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# IP制限用の CloudFront Function
resource "aws_cloudfront_function" "ip_restriction" {
  name    = "dev-ip-restriction"
  runtime = "cloudfront-js-2.0"
  comment = "Allow only my IP addresses"
  publish = true

  code = <<-EOF
    function handler(event) {
      var request = event.request;
      var clientIP = event.viewer.ip;
      var allowedIPs = ${jsonencode(var.my_ipv4_list)};

      if (!allowedIPs.includes(clientIP)) {
        return {
          statusCode: 403,
          statusDescription: "Forbidden",
          headers: {
            "content-type": { value: "text/plain" }
          },
          body: "Access Denied"
        };
      }

      return request;
    }
  EOF
}

resource "aws_cloudfront_distribution" "front" {
  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = "index.html"
  aliases             = [var.front_domain_name]
  price_class         = "PriceClass_200" # 日本・アジアを含む価格クラス

  origin {
    domain_name              = var.front_bucket_regional_domain_name
    origin_id                = "S3-${var.front_bucket_id}"
    origin_access_control_id = aws_cloudfront_origin_access_control.front.id
  }

  default_cache_behavior {
    allowed_methods        = ["GET", "HEAD", "OPTIONS"]
    cached_methods         = ["GET", "HEAD"]
    target_origin_id       = "S3-${var.front_bucket_id}"
    viewer_protocol_policy = "redirect-to-https"
    compress               = true
    cache_policy_id        = data.aws_cloudfront_cache_policy.caching_optimized.id

    dynamic "function_association" {
      for_each = length(var.my_ipv4_list) > 0 ? [1] : []
      content {
        event_type   = "viewer-request"
        function_arn = aws_cloudfront_function.ip_restriction.arn
      }
    }
  }

  # SPAルーティング対応（403/404をindex.htmlの200に変換）
  custom_error_response {
    error_code            = 403
    response_code         = 200
    response_page_path    = "/index.html"
    error_caching_min_ttl = 10
  }

  custom_error_response {
    error_code            = 404
    response_code         = 200
    response_page_path    = "/index.html"
    error_caching_min_ttl = 10
  }

  restrictions {
    geo_restriction {
      restriction_type = "whitelist"
      locations        =  ["JP"]
    }
  }

  viewer_certificate {
    acm_certificate_arn      = data.aws_acm_certificate.front.arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  tags = { Name = "${local.name_prefix}-cloudfront" }
}

# ------------------------------------------------------------------
# 3. S3 Bucket Policy (CloudFront OAC からのみ読み取り許可)
# ------------------------------------------------------------------
resource "aws_s3_bucket_policy" "front" {
  bucket = var.front_bucket_id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipalReadOnly"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${var.front_bucket_arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.front.arn
          }
        }
      }
    ]
  })
}

# ------------------------------------------------------------------
# 4. Route 53 Alias Records
# ------------------------------------------------------------------
# フロントエンド: dev.regex-hunting.com -> CloudFront
resource "aws_route53_record" "front" {
  zone_id = data.aws_route53_zone.front.zone_id
  name    = var.front_domain_name
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.front.domain_name
    zone_id                = aws_cloudfront_distribution.front.hosted_zone_id
    evaluate_target_health = false
  }
}

# バックエンドAPI: dev-api.regex-hunting.com -> ALB
resource "aws_route53_record" "api" {
  zone_id = data.aws_route53_zone.api.zone_id
  name    = var.api_domain_name
  type    = "A"

  alias {
    name                   = var.alb_dns_name
    zone_id                = var.alb_zone_id
    evaluate_target_health = true
  }
}
