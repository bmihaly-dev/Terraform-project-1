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

variable "bucket_name" {
  description = "Globally-unique S3 bucket name"
  type        = string
}

variable "folder_prefixes" {
  description = "Folder prefixes (end with /)"
  type        = list(string)
  default     = ["team-a/", "team-b/"]
}

variable "example_user_name" {
  description = "Create and attach example policies to this IAM user (leave empty to skip)"
  type        = string
  default     = ""
}

variable "example_role_name" {
  description = "Attach example policies to this existing IAM role (leave empty to skip)"
  type        = string
  default     = ""
}


# Module inputs, re-exposed for convenience:

variable "index_document" {
  type    = string
  default = "index.html"
}

variable "error_document" {
  type    = string
  default = "404.html"
}

variable "enable_spa_fallback" {
  type    = bool
  default = true
}

variable "price_class" {
  type    = string
  default = "PriceClass_100"
}

variable "aliases" {
  type    = list(string)
  default = []
}

variable "certificate_arn" {
  type    = string
  default = ""
}

variable "index_html_content" {
  type    = string
  default = null
}

variable "error_html_content" {
  type    = string
  default = null
}
variable "bucket_name_static"   { type = string }
variable "bucket_name_policies" { type = string }