module "network" {
  source  = "../network"
  name    = "network-${var.name}"
  azs     = slice(data.aws_availability_zones.available.names, 0, 2)
  db_port = var.db_port
  cidr    = var.vpc_cidr
}
module "database" {
  source                  = "../database"
  name                    = "${var.name}-db"
  db_name                 = replace(var.name, "-", "")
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
  lb_port             = 80
}
module "service_repo" {
  source = "../ecr"
  name   = "${var.name}-repo"
}

module "service" {
  source            = "../service"
  cluster_arn       = module.cluster.cluster_arn
  lb_listener_arn   = module.cluster.lb_lister_arn
  name              = "${var.name}-service"
  vpc_id            = module.network.vpc_id
  port              = 3000
  image             = "${module.service_repo.repository_url}:latest"
  subnet_ids        = module.network.private_subnets
  security_group_id = module.network.private_security_group
  configs = {
    ORIGIN        = "https://${module.cluster.cf_domain_name}"
    DB_SECRET_ARN = module.database.db_secret_arn
    DB_HOST       = module.database.db_host
    DB_PORT       = tostring(module.database.db_port)
    DB_NAME       = module.database.db_name
    S3_ENDPOINT   = "https://s3.${data.aws_region.current.region}.amazonaws.com"
    S3_BUCKET     = module.s3_bucket.s3_bucket_id
  }
  secrets       = []
  db_secret_arn = module.database.db_secret_arn
  s3_bucket_arn = module.s3_bucket.s3_bucket_arn
}
module "github_oidc" {
  source            = "../github_oidc"
  name              = var.name
  github_repository_subject_claim = var.github_repository_subject_claim
  repository_arn    = module.service_repo.repository_arn
  service_arn       = module.service.service_arn
}
