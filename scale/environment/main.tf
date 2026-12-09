module "network" {
  source  = "../network"
  name    = "network-${var.name}"
  azs     = slice(data.aws_availability_zones.available.names, 0, 2)
  db_port = var.db_port
  cidr    = "10.0.0.0/16"
}
module "database" {
  source                  = "../database"
  name                    = "${var.name}-db"
  db_name                 = var.name
  database_security_group = module.network.database_security_group
  db_port                 = var.db_port
  database_subnet_name    = module.network.database_subnet_group_name
}

module "cluster" {
  source              = "../cluster"
  name                = "${var.name}-cluster"
  vpc_id              = module.network.vpc_id
  subnets             = module.network.private_subnets
  security_groups     = [module.network.private_security_group]
  security_group_name = module.network.private_security_group_name
  lb_port = 4566
}

module "service" {
  source = "../service"
  cluster_arn = module.cluster.cluster_arn
  lb_listener_arn = module.cluster.lb_lister_arn
  name = "${var.name}-service"
  vpc_id = module.network.vpc_id
  port = 3000
  subnet_ids = module.network.private_subnets
  security_group_name = module.network.private_security_group_name
}