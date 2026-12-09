# output "cf_domain_name" {
#   value = module.cluster.cf_domain_name
# }

output "vpc_id" {
  value = module.network.vpc_id
}
output "cluster_arn" {
  value = module.cluster.cluster_arn
}


output "lb_dns_name" {
  value = module.cluster.lb_dns_name
}