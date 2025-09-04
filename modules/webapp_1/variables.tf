variable "vpc_id"           { 
     type = string 
     }
variable "subnet_id"        {
      type = string 
      }   # publikus subnet
variable "instance_count"   {
      type = number 
      default = 1
      }
variable "key_pair_name"    {
      type = string 
      }   # aws_key_pair.*.key_name
variable "instance_type"    {
     type = string 
     default = "t3.micro" 
     }

