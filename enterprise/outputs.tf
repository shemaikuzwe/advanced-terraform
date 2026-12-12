output "cluster_endpoint" {
  value = module.staging.cluster_endpoint
}
output "cluster_name" {
  value = module.staging.cluster_name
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