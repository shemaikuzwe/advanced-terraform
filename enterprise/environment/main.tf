module "network" {
  source  = "../../scale/network"
  name    = var.name
  azs     = slice(data.aws_availability_zones.azs.names, 0, 2)
}

module "cluster" {
  source             = "../cluster"
  name               = "${var.name}-cluster"
  private_subnets    = module.network.private_subnets
  vpc_id             = module.network.vpc_id
  security_group_ids = [module.network.private_security_group]
  db_secret_arn      = module.database.db_secret_arn
  s3_bucket_arn      = module.s3_bucket.s3_bucket_arn
  deploy_role_arn = module.github_oidc.role_arn
}


module "ecr" {
  source = "../../scale/ecr"
  name   = var.name
}

module "database" {
  source                  = "../../scale/database"
  name                    = "${var.name}-database"
  db_name                 = replace(var.name, "-", "")
  database_subnet_name    = module.network.database_subnet_group_name
  database_security_group = module.network.database_security_group
}


module "github_oidc" {
  source = "../github_oidc"
  cluster_arn = module.cluster.cluster_arn
  github_repository_subject_claim = var.github_repository_subject_claim
  name = var.name
  repository_arn = module.ecr.repository_arn
}
resource "aws_security_group_rule" "db_from_app" {
  type                     = "ingress"
  description              = "App pods to postgres"
  security_group_id        = module.network.database_security_group
  source_security_group_id = module.cluster.cluster_security_group
  protocol                 = "tcp"
  from_port                = 5432
  to_port                  = 5432
  
}