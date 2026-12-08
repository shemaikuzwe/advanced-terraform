resource "aws_key_pair" "web_key" {
  key_name = "web"
  public_key = file(pathexpand("~/.ssh/id_ed25519.pub"))
}
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  description = "Allow ssh access for the ec2"
  security_group_id = data.aws_security_group.default.id
  cidr_ipv4 = "0.0.0.0/0"
  ip_protocol = "tcp"
  from_port = 22
  to_port = 22
}
resource "aws_vpc_security_group_ingress_rule" "http" {
  description = "Allow http "
  security_group_id = data.aws_security_group.default.id
  cidr_ipv4 = "0.0.0.0/0"
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
}
module "ec2_instance" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  name = "web1"

  instance_type = "t3.micro"
  vpc_security_group_ids = [data.aws_security_group.default.id]
  key_name      = aws_key_pair.web_key.key_name
  monitoring    = false
  subnet_id     = data.aws_subnets.default.ids[0]
  user_data = <<-EOF
   #!/bin/bash
   apt-get update
   apt-get install -y nginx
   nginx
  EOF
  ami = "ami-61ad6e59d7b0"
  tags = {
    Terraform   = "true"
    Environment = "dev"
  }
}
