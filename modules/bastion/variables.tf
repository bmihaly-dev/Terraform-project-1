
variable "project_name" { type = string } # or "name" if that’s what you used
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "key_pair_name" { type = string } # <-- this is what the error says it expects
variable "ssh_ingress_cidr" { type = string }

variable "ami_id" { type = string }