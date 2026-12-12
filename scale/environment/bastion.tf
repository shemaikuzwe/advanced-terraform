
module "bastion" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "6.4.1"

  associate_public_ip_address = false
  instance_type               = "t3a.micro"
  key_name                    = module.bastion_key.private_key_pem
  monitoring                  = true
  name                        = "${var.name}-bastion"
  subnet_id                   = module.network.private_subnets[0]
  user_data = base64decode(templatefile("${path.module}/user-data.tpl", {
    ts_key   = var.ts_key
    vpc_cidr = var.vpc_cidr
  }))
  vpc_security_group_ids = [
    module.network.private_security_group
  ]
}