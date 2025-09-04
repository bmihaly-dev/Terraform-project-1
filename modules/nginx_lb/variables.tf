variable "project_name" { type = string }
variable "vpc_id" { type = string }
variable "public_subnet_id" { type = string }
variable "key_name" { type = string }
variable "backend_ips" { type = list(string) }
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
variable "my_ip_cidr" {
  type    = string
  default = "0.0.0.0/0"
}