resource "aws_lb_target_group" "service" {
  deregistration_delay              = 60
  load_balancing_cross_zone_enabled = true
  port                              = var.port
  protocol                          = "HTTP"
  vpc_id                            = var.vpc_id
  target_type                       = "ip"
  health_check {
    enabled             = true
    healthy_threshold   = 5
    interval            = 30
    matcher             = "200"
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 2
  }
}

resource "aws_lb_listener_rule" "service" {
  listener_arn = var.lb_listener_arn

  action {
    target_group_arn = aws_lb_target_group.service.arn
    type             = "forward"
  }

  condition {
    path_pattern {
      values = ["/*"]
    }
  }
}
module "this" {
  source      = "terraform-aws-modules/ecs/aws//modules/service"
  family      = var.name
  name        = var.name
  cluster_arn = var.cluster_arn
  subnet_ids  = var.subnet_ids
  load_balancer = {
    service = {
      target_group_arn = aws_lb_target_group.service.arn
      container_name   = var.name
      container_port   = var.port
    }
  }
  container_definitions = {
    (var.name) = {
      cpu       = 512
      memory    = 1024
      essential = true
      image     = "public.ecr.aws/aws-containers/ecsdemo-frontend:776fd50"
      portMappings = [
        {
          name          = var.name
          containerPort = var.port
          protocol      = "tcp"
        }
      ]
    }
  }
  security_group_name = var.security_group_name
}
