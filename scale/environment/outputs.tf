output "cf_domain_name" {
  value = module.cluster.cf_domain_name
}

output "vpc_id" {
  value = module.network.vpc_id
}
output "cluster_arn" {
  value = module.cluster.cluster_arn
}
output "repository_url" {
  value = module.service_repo.repository_url
}
output "lb_dns_name" {
  value = module.cluster.lb_dns_name
}
output "bucket_name" {
  value = module.s3_bucket.s3_bucket_id
}
output "bucket_endpoint" {
  value = module.s3_bucket.s3_bucket_bucket_domain_name
}