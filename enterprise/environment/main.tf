module "network" {
  source  = "../../scale/network"
  db_port = 4566
  name    = var.name
  azs     = slice(data.aws_availability_zones.azs.names, 0, 2)
}

module "cluster" {
  source          = "../cluster"
  name            = "${var.name}-cluster"
  private_subnets = module.network.private_subnets
  vpc_id          = module.network.vpc_id
}
