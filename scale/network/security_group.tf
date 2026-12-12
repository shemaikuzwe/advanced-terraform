module "security_group_db" {
  source = "terraform-aws-modules/security-group/aws"

  description = "Security group for db subnet"


  name   = "${var.name}-db"
  vpc_id = module.vpc.vpc_id
  
  # allows 2+ modules to change the security group rules. current one and eks environment module
  enable_exclusive_rules = false
  ingress_rules = {
    self-all = {
      ip_protocol                  = "-1"
      from_port                    = "-1"
      to_port                      = "-1"
      referenced_security_group_id = "self"
      description                  = "All traffic from members of this database subnet"
    }
    db-allow-private = {
      ip_protocol                  = "tcp",
      referenced_security_group_id = module.security_group_private.id
      from_port                    = var.db_port
      to_port                      = var.db_port
      description                  = "Allow private subnet to access db"
    }
  }
  egress_rules = {
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }
}

module "security_group_private" {
  source = "terraform-aws-modules/security-group/aws"

  description = "Security group for private subnet"

  name   = "${var.name}-private"
  vpc_id = module.vpc.vpc_id


  ingress_rules = {
    self-all = {
      ip_protocol                  = "-1"
      from_port                    = "-1"
      to_port                      = "-1"
      referenced_security_group_id = "self"
      description                  = "All traffic from members of this private subnet"
    }
  }
  egress_rules = {
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

}
