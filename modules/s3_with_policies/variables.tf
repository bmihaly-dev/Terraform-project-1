variable "bucket_name" {
  description = "Globally-unique S3 bucket name"
  type        = string
}

variable "folder_prefixes" {
  description = "List of folder prefixes (end with /) to generate policies for"
  type        = list(string)
  default     = ["team-a/", "team-b/"]
}

# Optional: who to attach the example policies to (user OR role name). Leave empty to skip.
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