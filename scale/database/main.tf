module "this" {
  source = "terraform-aws-modules/rds/aws"

  identifier                     = var.db_name
  instance_use_identifier_prefix = true

  create_db_option_group    = false
  create_db_parameter_group = false

  engine               = "postgres"
  engine_version       = "17"
  family               = "postgres17" # DB parameter group
  major_engine_version = "17"         # DB option group
  instance_class       = "db.t3.micro"

  allocated_storage = 20

  db_name  = var.db_name
  username = var.db_user
  port     = var.db_port


  db_subnet_group_name = var.database_subnet_name
  vpc_security_group_ids = [var.database_security_group]


  maintenance_window      = "sun:00:00-sun:03:00"
  backup_window           = "03:00-06:00"
  backup_retention_period = 0
}
