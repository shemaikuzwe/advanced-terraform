module "this" {
  source = "terraform-aws-modules/ecs/aws//modules/service"
  family = var.name
  # subnet_ids =
  load_balancer = {
    service = {
      target_group_arn = var.load_balancer_arn
      container_name   = var.name
      container_port   = 80
    }
  }
  container_definitions = {
    var.name = {
      cpu       = 512
      memory    = 1024
      essential = true
      image     = "public.ecr.aws/aws-containers/ecsdemo-frontend:776fd50"
      portMappings = [
        {
          name          = var.name
          containerPort = 80
          protocol      = "tcp"
        }
      ]
    }

  }
  cluster_arn = var.cluster_arn
}
