output "bucket_name" {
  value = aws_s3_bucket.this.bucket
}

output "prefix_policies_read" {
  value = { for k, v in aws_iam_policy.read_only_per_prefix : k => v.arn }
}

output "prefix_policies_write" {
  value = { for k, v in aws_iam_policy.write_only_per_prefix : k => v.arn }
}

output "prefix_policies_read_write" {
  value = { for k, v in aws_iam_policy.read_write_per_prefix : k => v.arn }
}