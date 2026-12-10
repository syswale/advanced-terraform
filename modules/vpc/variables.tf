variable "name" {
  description = "Name prefix for every resource in this VPC"
  type        = string
}

variable "cidr_block" {
  description = "CIDR range for the whole VPC, e.g. 10.0.0.0/16"
  type        = string

  validation {
    condition     = can(cidrhost(var.cidr_block, 0))
    error_message = "cidr_block must be a valid IPv4 CIDR, e.g. 10.0.0.0/16."
  }
}

variable "public_subnets" {
  description = "Public subnets keyed by a short name, each with a CIDR and an availability zone"
  type = map(object({
    cidr = string
    az   = string
  }))

  validation {
    condition     = length(var.public_subnets) >= 1
    error_message = "Define at least one public subnet."
  }

  validation {
    condition     = alltrue([for s in values(var.public_subnets) : can(cidrhost(s.cidr, 0))])
    error_message = "Every public subnet cidr must be a valid IPv4 CIDR."
  }
}

variable "tags" {
  description = "Extra tags added to every resource"
  type        = map(string)
  default     = {}
}
