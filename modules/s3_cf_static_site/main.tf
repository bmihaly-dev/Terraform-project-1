locals {
  has_aliases = length(var.aliases) > 0
}

# -------------------
# Private S3 bucket
# -------------------
resource "aws_s3_bucket" "site" {
  bucket        = var.bucket_name
  force_destroy = false

  tags = { Project = "tf-static-site" }
}

resource "aws_s3_bucket_ownership_controls" "site" {
  bucket = aws_s3_bucket.site.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_public_access_block" "site" {
  bucket                  = aws_s3_bucket.site.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "site" {
  bucket = aws_s3_bucket.site.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "site" {
  bucket = aws_s3_bucket.site.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# -------------------
# Upload sample files
# -------------------
resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.site.id
  key          = var.index_document
  content      = var.index_html_content
  content_type = "text/html"
}

resource "aws_s3_object" "error" {
  bucket       = aws_s3_bucket.site.id
  key          = var.error_document
  content      = var.error_html_content
  content_type = "text/html"
}

# -------------------
# CloudFront + OAC
# -------------------
resource "aws_cloudfront_origin_access_control" "oac" {
  name                              = "oac-${var.bucket_name}"
  description                       = "OAC for ${var.bucket_name}"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "this" {
  enabled             = true
  comment             = "Static site for ${var.bucket_name}"
  default_root_object = var.index_document
  price_class         = var.price_class

  aliases = var.aliases

  origin {
    origin_id                = "s3-origin-${var.bucket_name}"
    domain_name              = aws_s3_bucket.site.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
  }

default_cache_behavior {
    target_origin_id       = "s3-origin-${var.bucket_name}"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET", "HEAD", "OPTIONS"]
    cached_methods  = ["GET", "HEAD"]

    compress = true

    cache_policy_id          = var.cache_policy_id
    origin_request_policy_id = var.origin_request_policy_id
  }

restrictions {
geo_restriction {
      restriction_type = "none"
    }
  }

viewer_certificate {
    # If you use aliases, you MUST provide an ACM cert in us-east-1
    acm_certificate_arn            = local.has_aliases ? var.certificate_arn : null
    ssl_support_method             = local.has_aliases ? "sni-only" : null
    minimum_protocol_version       = "TLSv1.2_2021"
    cloudfront_default_certificate = local.has_aliases ? false : true
  }

  # SPA fallback: map 403/404 to index.html as HTTP 200
dynamic "custom_error_response" {
    for_each = var.enable_spa_fallback ? toset([403, 404]) : toset([])
    content {
      error_code            = custom_error_response.value
      response_page_path    = "/${var.index_document}"
      response_code         = 200
      error_caching_min_ttl = 0
    }
  }

  depends_on = [
    aws_s3_object.index,
    aws_s3_object.error
  ]
}

# -------------------
# Bucket policy for OAC
# -------------------
data "aws_iam_policy_document" "oac_read" {
  statement {
    sid     = "AllowCloudFrontOACRead"
    effect  = "Allow"
    actions = ["s3:GetObject"]
    resources = [
      "${aws_s3_bucket.site.arn}/*"
    ]
    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.this.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "site" {
  bucket = aws_s3_bucket.site.id
  policy = data.aws_iam_policy_document.oac_read.json
}