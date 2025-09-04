output "public_ips" {
  description = "A webapp EC2 példányok publikus IP címei"
  value       = [for i in aws_instance.web : i.public_ip]
}
output "private_ips" {
  description = "Private IPv4 addresses for the created instances"
  value       = aws_instance.web[*].private_ip
}