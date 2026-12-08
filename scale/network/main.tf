# subnetting
module "subnets_addr" {
    source  = "hashicorp/subnets/cidr"
    base_cidr_block = var.cidr
    networks = flatten([
      for k,v in local.subnet:[
      for az in var.azs:{
        name ="${k}-${az}"
        new_bits=v
      }
      ]
    ])
}

module "vpc" {
  source = "terraform-aws-modules/vpc/aws"

  name = var.name
  cidr = var.cidr

  azs             = var.azs
  private_subnets = [for az in var.azs : module.subnets_addr.network_cidr_blocks["private-${az}"]]
  public_subnets  = [for az in var.azs: module.subnets_addr.network_cidr_blocks["public-${az}"] ]
  database_subnets= [for az in var.azs : module.subnets_addr.network_cidr_blocks["database-${az}"]]

  enable_nat_gateway = true
  enable_vpn_gateway = false
  single_nat_gateway = true
  default_security_group_ingress = [
    {
      self:true
    }
  ]
}
