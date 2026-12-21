variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "github_owner" {
  description = "GitHub user or organisation that owns the repository"
  type        = string
  default     = "syswale"
}

variable "github_repo" {
  description = "Repository allowed to assume the plan role"
  type        = string
  default     = "advanced-terraform"
}

variable "state_bucket" {
  description = "S3 bucket that holds Terraform state"
  type        = string
  default     = "olawale-tf-state-bucket-2026"
}
