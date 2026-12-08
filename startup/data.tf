data "aws_vpc" "default_vpc" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default_vpc.id]
  }
}
data "aws_security_group" "default" {
  name = "default"

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default_vpc.id]
  }
}
# data "aws_ami" "ubuntu" {
#   most_recent = true
#   owners = ["679593333241"]
#   filter {
#   name = "name"
#   values = ["ubuntu-minimal/images/hvm-ssd/ubuntu-focal-20.04-*"]
#   }
#   filter {
#       name   = "virtualization-type"
#       values = ["hvm"]
#   }
# }
