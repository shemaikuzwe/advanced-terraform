# output "cf_domain_name" {
#   value = module.staging.cf_domain_name
# }


output "vpc_id" {
  value = module.staging.vpc_id
}
output "cluster_arn" {
  value = module.staging.cluster_arn
}


output "lb_dns_name" {
  value = module.staging.lb_dns_name
}