variable "aws_region" {
  type = string
}

variable "project_name" {
  type = string
}
variable "do_i_want_bastion" {
  type    = bool
  default = true
}
variable "key_name" {
  description = "misi.pub. If empty, we'll create one."
  type        = string
  default     = ""
}

variable "instance_count" {
  type = number
  
}
