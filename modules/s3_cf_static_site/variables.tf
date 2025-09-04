variable "bucket_name" {
  description = "Globally-unique S3 bucket name"
  type        = string
}

variable "index_document" {
  description = "Default root object (homepage)"
  type        = string
  default     = "index.html"
}

variable "error_document" {
  description = "Error page (also used for SPA fallback if enable_spa_fallback=true)"
  type        = string
  default     = "404.html"
}

variable "enable_spa_fallback" {
  description = "Map 403/404 to index_document with HTTP 200 (useful for SPAs with client-side routing)"
  type        = bool
  default     = true
}

variable "price_class" {
  description = "CloudFront price class (PriceClass_100, _200, or _All)"
  type        = string
  default     = "PriceClass_100"
}

variable "aliases" {
  description = "Optional custom domain names for the distribution (e.g., ['www.example.com'])"
  type        = list(string)
  default     = []
}

variable "certificate_arn" {
  description = "ACM certificate ARN (in us-east-1) required if aliases are set"
  type        = string
  default     = ""
}

# Optional: demo HTML content; override if you like
variable "index_html_content" {
  type    = string
  default = "<!doctype html><html><head><meta charset='utf-8'><title>It works</title></head><body><h1>CloudFront + S3 (OAC)</h1><p>Hello from Terraform.</p></body></html>"
}

variable "error_html_content" {
  type    = string
  default = "<!doctype html><html><head><meta charset='utf-8'><title>Not found</title></head><body><h1>404</h1><p>Page not found.</p></body></html>"
}

# Managed policy IDs (leave defaults)
variable "cache_policy_id" {
  description = "Managed Cache Policy: CachingOptimized"
  type        = string
  default     = "658327ea-f89d-4fab-a63d-7e88639e58f6"
}

variable "origin_request_policy_id" {
  description = "Managed Origin Request Policy: CORS-S3Origin (or Simple)"
  type        = string
  default     = "88a5eaf4-2fd4-4709-b370-b4c650ea3fcf" # CORS-S3Origin
}