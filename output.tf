
output "ssh_command_bastion" {
  value       = "ssh -i ~/.ssh/misi.pem ubuntu@${module.bastion[0].public_ip}"
  description = "SSH parancs a bastion hosthoz"
}
output "bucket_name" {
  value = module.s3_with_policies.bucket_name
}

output "prefix_policies_read" {
  value = module.s3_with_policies.prefix_policies_read
}

output "prefix_policies_write" {
  value = module.s3_with_policies.prefix_policies_write
}

output "prefix_policies_read_write" {
  value = module.s3_with_policies.prefix_policies_read_write
}

output "cloudfront_url" {
  value = "https://${module.static_site.cloudfront_domain_name}"
}