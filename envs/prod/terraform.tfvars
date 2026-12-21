environment = "prod"
region      = "us-east-1"
vpc_cidr    = "10.20.0.0/16"

public_subnets = {
  a = { cidr = "10.20.1.0/24", az = "us-east-1a" }
  b = { cidr = "10.20.2.0/24", az = "us-east-1b" }
  c = { cidr = "10.20.3.0/24", az = "us-east-1c" }
}
