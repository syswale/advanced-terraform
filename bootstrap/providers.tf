provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = "advanced-terraform"
      Component = "bootstrap"
      ManagedBy = "terraform"
    }
  }
}
