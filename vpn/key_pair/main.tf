resource "tls_private_key" "key" {
  algorithm = "ED25519"
  rsa_bits  = 4096
}

resource "aws_key_pair" "key_pair" {
  key_name   = "${var.name}-${var.key_name}"
  public_key = tls_private_key.key.public_key_openssh
}

module "private-key" {
  source  = "terraform-aws-modules/ssm-parameter/aws"
  version = "1.1.2"

  name        = "/${var.name}/${var.key_name}/private-key"
  secure_type = true
  value       = tls_private_key.key.private_key_pem
}