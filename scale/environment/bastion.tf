
module "bastion" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "6.4.1"

  associate_public_ip_address = false
  instance_type               = "t3a.micro"
  key_name                    = aws_key_pair.key_pair.key_name
  monitoring                  = true
  name                        = "${var.name}-bastion"
  subnet_id                   = module.network.private_subnets[0]
  user_data_base64  = base64encode(templatefile("${path.module}/user-data.tpl", {
    ts_key   = var.ts_key
    vpc_cidr = var.vpc_cidr
  }))
  vpc_security_group_ids = [
    module.network.private_security_group
  ]
}


resource "tls_private_key" "key" {
  algorithm = "ED25519"
  rsa_bits  = 4096
}

resource "aws_key_pair" "key_pair" {
  key_name   = "${var.name}-bastion"
  public_key = tls_private_key.key.public_key_openssh
}

module "private-key" {
  source  = "terraform-aws-modules/ssm-parameter/aws"
  version = "1.1.2"

  name        = "/${var.name}/bastion/private-key"
  secure_type = true
  value       = tls_private_key.key.private_key_pem
}