variable "project" {
  description = "Project name, used in resource names and tags"
  type        = string
  default     = "advanced-terraform"
}

variable "environment" {
  description = "Deployment environment"
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be dev or prod."
  }
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR range for this environment's VPC"
  type        = string
}

variable "public_subnets" {
  description = "Public subnets keyed by a short name"
  type = map(object({
    cidr = string
    az   = string
  }))
}
