output "public_subnet_ids" {
  value       = aws_subnet.public.id
  description = "Public subnet ID-k"
}

output "bmisi_demo_id" {
  value = aws_vpc.bmisi_demo.id
}