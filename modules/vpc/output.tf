
output "public_subnet_id" { value = aws_subnet.public.id }
output "private_subnet_id" { value = aws_subnet.private.id }


output "public_subnet_ids" { value = [aws_subnet.public.id] }
output "private_subnet_ids" { value = [aws_subnet.private.id] }

output "bmisi_demo_id" {
  value = aws_vpc.bmisi_demo.id
}