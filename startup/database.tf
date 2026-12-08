module "db" {
  source = "terraform-aws-modules/rds/aws"

  identifier                     = "web-db"
  instance_use_identifier_prefix = true

  create_db_option_group    = false
  create_db_parameter_group = false

  engine               = "postgres"
  engine_version       = "17"
  family               = "postgres17" # DB parameter group
  major_engine_version = "17"         # DB option group
  instance_class       = "db.t4g.large"
  
  allocated_storage = 20

  db_name  =var.db_name
  username = var.db_user
  port     = 4510

  subnet_ids = data.aws_subnets.default.ids
  vpc_security_group_ids = [data.aws_security_group.default.id]


  maintenance_window      = "mon:00:00-mon:03:00"
  backup_window           = "03:00-06:00"
  backup_retention_period = 0 
}
