output "service_ip_address" {
  value = module.service.private_ip
}

output "bastion_ip_address" {
  value = module.bastion.private_ip
}

output "vpc_id" {
  value = module.network.vpc_id
}