module "network" {
  source = "../scale/network"
  azs    = ["us-east-1a", "us-east-1b"]
  cidr   = "10.0.0.0/16"
  name   = local.name
}


module "bastion" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "6.4.1"

  associate_public_ip_address = false
  instance_type               = "t3a.micro"
  key_name                    = module.bastion_key.private_key_pem
  monitoring                  = true
  name                        = "${local.name}-bastion"
  subnet_id                   = module.network.private_subnets[0]
  user_data_base64 = base64encode(templatefile("${path.module}/user-data.tpl", {
    ts_key   = var.ts_key
    vpc_cidr = "10.0.0.0/16"
  }))
  vpc_security_group_ids = [
    module.network.private_security_group
  ]
}

module "service" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "6.4.1"

  associate_public_ip_address = false
  instance_type               = "t3a.micro"
  key_name                    = module.service_key.private_key_pem
  monitoring                  = true
  name                        = "${local.name}-service"
  subnet_id                   = module.network.private_subnets[0]

  vpc_security_group_ids = [
    module.network.private_security_group
  ]
}
module "bastion_key" {
  source   = "./key_pair"
  name     = local.name
  key_name = "bastion"
}


module "service_key" {
  source   = "./key_pair"
  name     = local.name
  key_name = "service"
}
