output "cluster_endpoint" {
  value = module.staging.cluster_endpoint
}
output "cluster_name" {
  value = module.staging.cluster_name
}



output "vpc_id" {
  value = module.staging.vpc_id
}

output "cf_domain_name" {
  value = module.staging.cf_domain_name
}

output "repository_url" {
  value = module.staging.repository_url
}

output "bucket_name" {
  value = module.staging.bucket_name
}
output "bucket_endpoint" {
  value = module.staging.bucket_endpoint
}

output "db_name" {
  value = module.staging.db_name
}

output "db_host" {
  value = module.staging.db_host
}

output "db_secret_arn" {
  value = module.staging.db_secret_arn
}
output "github_role_arn" {
  value = module.staging.github_role_arn
}

data "aws_caller_identity" "current" {}

locals {
  kube_context = "${data.aws_caller_identity.current.account_id}@${module.staging.cluster_name}.${local.region}.eksctl.io"
}

output "connect_kubectl" {
  value = "aws eks update-kubeconfig --name ${module.staging.cluster_name} --region ${local.region} --alias '${local.kube_context}'"
}

output "use_context" {
  value = "kubectl config use-context '${local.kube_context}'"
}