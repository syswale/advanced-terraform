module "vpc" {
  source = "../../modules/vpc"

  name           = "${var.project}-${var.environment}"
  cidr_block     = var.vpc_cidr
  public_subnets = var.public_subnets
}
