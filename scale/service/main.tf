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
  task_exec_ssm_param_arns = [for s in module.parameter_store : s.ssm_parameter_arn]
  tasks_iam_role_statements = [
    {
      sid : "ReadDbSecret"
      actions : ["secretsmanager:GetSecretValue"]
      resources = [var.db_secret_arn]
    },
    {
      sid       = "ReceiptsBucket"
      actions   = ["s3:PutObject", "s3:GetObject", "s3:DeleteObject"]
    resources = ["${var.s3_bucket_arn}/*"]
    }
  ]
  container_definitions = {
    (var.name) = {
      cpu       = 512
      memory    = 1024
      essential = true
      image     = var.image
      environment = [
        for item_name, item in var.configs : {
          name  = upper(replace(item_name, "-", "_"))
          value = item
        }
      ]
      secrets = [
        for item in var.secrets : {
          valueFrom = module.parameter_store[item].ssm_parameter_arn
          name      = upper(replace(item, "-", "_"))
        }
      ]
      portMappings = [
        {
          name          = var.name
          containerPort = var.port
          protocol      = "tcp"
        }
      ]
    }
  }
  create_security_group = false
  security_group_ids = [var.security_group_id]
}
module "parameter_store" {
  source = "terraform-aws-modules/ssm-parameter/aws"

  for_each             = { for item in var.secrets : item => item }
  ignore_value_changes = true
  secure_type          = true
  name                 = "/${var.name}/service/${lower(replace(each.key, "-", "_"))}"
  value                = "example"
}
