terraform {
  backend "s3" {
    bucket       = "olawale-tf-state-bucket-2026"
    key          = "envs/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
