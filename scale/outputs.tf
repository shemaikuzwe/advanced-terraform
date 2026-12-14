output "cf_domain_name" {
  value = module.staging.cf_domain_name
}

output "vpc_id" {
  value = module.staging.vpc_id
}
output "cluster_arn" {
  value = module.staging.cluster_arn
}

output "repository_url" {
  value = module.staging.repository_url
}
output "lb_dns_name" {
  value = module.staging.lb_dns_name
}

output "bucket_name" {
  value = module.staging.bucket_name
}
output "bucket_endpoint" {
  value = module.staging.bucket_endpoint
}

output "github_oidc_role_arn" {
  value = module.staging.github_oidc_role_arn
}