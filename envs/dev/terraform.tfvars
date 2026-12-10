environment = "dev"
region      = "us-east-1"
vpc_cidr    = "10.10.0.0/16"

public_subnets = {
  a = { cidr = "10.10.1.0/24", az = "us-east-1a" }
  b = { cidr = "10.10.2.0/24", az = "us-east-1b" }
}
