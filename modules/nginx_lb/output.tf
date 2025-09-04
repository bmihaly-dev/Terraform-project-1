output "public_ip" { value = aws_instance.nginx_lb.public_ip }
output "public_dns" { value = aws_instance.nginx_lb.public_dns }
output "sg_id" { value = aws_security_group.nginx_lb.id }