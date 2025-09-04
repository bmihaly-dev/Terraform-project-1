resource "aws_s3_bucket" "this" {
  bucket        = var.bucket_name
  force_destroy = false
  tags = {
    Project = "tf-s3-folder-policies"
  }
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

locals {
  bucket_arn = aws_s3_bucket.this.arn
  object_arn = "${aws_s3_bucket.this.arn}/*"
  # Helpful map of prefix -> ARN for objects
  prefix_object_arns = {
    for p in var.folder_prefixes :
    p => "${aws_s3_bucket.this.arn}/${p}*"
  }
}

# -------------------------------
# Policy builders (per prefix)
# -------------------------------

# READ-ONLY: List (limited to prefix) + GetObject on that prefix
data "aws_iam_policy_document" "read_only_per_prefix" {
  for_each = local.prefix_object_arns

  statement {
    sid       = "ListBucketLimitedToPrefix"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [local.bucket_arn]

    # Limit the 'list' to given folder
    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = [each.key]
    }
  }

  statement {
    sid       = "GetObjectsUnderPrefix"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = [each.value]
  }
}

resource "aws_iam_policy" "read_only_per_prefix" {
  for_each    = data.aws_iam_policy_document.read_only_per_prefix
  name        = "s3-${var.bucket_name}-${replace(each.key, "/", "-")}-read"
  description = "Read-only access to s3://${var.bucket_name}/${each.key}"
  policy      = each.value.json
}

# WRITE-ONLY (upload/delete) to prefix (no GetObject)
data "aws_iam_policy_document" "write_only_per_prefix" {
  for_each = local.prefix_object_arns

  # Allow put/copy/delete objects under the prefix
  statement {
    sid    = "WriteObjectsUnderPrefix"
    effect = "Allow"
    actions = [
      "s3:PutObject",
      "s3:AbortMultipartUpload",
      "s3:DeleteObject"
    ]
    resources = [each.value]
  }

  # Optional: allow listing only at that prefix (helps SDKs do uploads in folders)
  statement {
    sid       = "ListBucketLimitedToPrefix"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [local.bucket_arn]
    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = [each.key]
    }
  }
}

resource "aws_iam_policy" "write_only_per_prefix" {
  for_each    = data.aws_iam_policy_document.write_only_per_prefix
  name        = "s3-${var.bucket_name}-${replace(each.key, "/", "-")}-write"
  description = "Write-only access to s3://${var.bucket_name}/${each.key}"
  policy      = each.value.json
}

# READ-WRITE to prefix
data "aws_iam_policy_document" "read_write_per_prefix" {
  for_each = local.prefix_object_arns

  statement {
    sid       = "ListBucketLimitedToPrefix"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [local.bucket_arn]
    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = [each.key]
    }
  }

  statement {
    sid    = "ReadWriteObjectsUnderPrefix"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:AbortMultipartUpload",
      "s3:DeleteObject"
    ]
    resources = [each.value]
  }
}

resource "aws_iam_policy" "read_write_per_prefix" {
  for_each    = data.aws_iam_policy_document.read_write_per_prefix
  name        = "s3-${var.bucket_name}-${replace(each.key, "/", "-")}-rw"
  description = "Read/write access to s3://${var.bucket_name}/${each.key}"
  policy      = each.value.json
}

# -----------------------------------
# (Optional) Example IAM attachments
# -----------------------------------

# Create a demo user if you pass example_user_name
resource "aws_iam_user" "example" {
  count = length(var.example_user_name) > 0 ? 1 : 0
  name  = var.example_user_name
}

# Attach TEAM A read-only + TEAM B read-write to the example principal
# Adjust which policies you attach as you like.
locals {
  example_policy_arns = length(var.folder_prefixes) > 0 ? [
    # attach read to the first prefix
    aws_iam_policy.read_only_per_prefix[var.folder_prefixes[0]].arn,

    # and rw to the second prefix if exists
    can(length(var.folder_prefixes) > 1) ?
    aws_iam_policy.read_write_per_prefix[var.folder_prefixes[1]].arn : null
  ] : []
}

# Attach to user
resource "aws_iam_user_policy_attachment" "example" {
  for_each = length(var.example_user_name) > 0 ? {
    for arn in compact(local.example_policy_arns) : arn => arn
  } : {}

  user       = aws_iam_user.example[0].name
  policy_arn = each.value
}

# Attach to an existing role if example_role_name is provided
resource "aws_iam_role_policy_attachment" "example_role" {
  for_each = length(var.example_role_name) > 0 ? {
    for arn in compact(local.example_policy_arns) : arn => arn
  } : {}

  role       = var.example_role_name
  policy_arn = each.value
}