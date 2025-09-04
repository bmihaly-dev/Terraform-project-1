
output "public_ip_address" {
  value = "asd"
}

output "public_ip"  { value = aws_instance.bastion.public_ip }
output "public_dns" { value = aws_instance.bastion.public_dns }
output "id"         { value = aws_instance.bastion.id }