output "database_security_group" {
  value = module.security_group_db.id
}
output "database_subnets" {
  value = module.vpc.database_subnets
}

output "database_subnet_group_name" {
  value = module.vpc.database_subnet_group_name
}
output "private_security_group" {
  value = module.security_group_private.id
}

output "private_security_group_name" {
  value = module.security_group_private.name
}
output "private_subnets" {
  value = module.vpc.private_subnets
}

output "public_subnets" {
  value = module.vpc.public_subnets
}

output "vpc_id" {
  value = module.vpc.vpc_id
}
output "vpc_name" {
  value = module.vpc.name
}
