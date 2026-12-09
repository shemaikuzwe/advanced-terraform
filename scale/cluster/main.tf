module "ecs_cluster" {
  source  = "terraform-aws-modules/ecs/aws//modules/cluster"
  name = var.name
  cluster_capacity_providers = ["FARGATE","FARGATE_SPOT"]
  default_capacity_provider_strategy = {
    FARGATE = {
      weight = 50
      base   = 20
    }
    FARGATE_SPOT = {
      weight = 50
    }
  }
  vpc_id = var.vpc_id
  security_group_name = var.security_group_name
}