output "cluster_endpoint" {
  value = module.cluster.cluster_endpoint
}

output "github_role_arn" {
  value = module.github_oidc.role_arn
}
output "cluster_name" {
  value = module.cluster.cluster_name
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "cf_domain_name" {
  value = module.cluster.cf_domain_name
}

output "repository_url" {
  value = module.ecr.repository_url
}

output "bucket_name" {
  value = module.s3_bucket.s3_bucket_id
}
output "bucket_endpoint" {
  value = module.s3_bucket.s3_bucket_bucket_domain_name
}

output "db_name" {
  value = module.database.db_name
}

output "db_host" {
  value = module.database.db_host
}

output "db_secret_arn" {
  value = module.database.db_secret_arn
}