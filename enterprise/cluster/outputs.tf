output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}
output "cluster_name" {
  value = module.eks.cluster_name
}
output "cluster_arn" {
  value = module.eks.cluster_arn
}
output "cf_domain_name" {
  value = aws_cloudfront_distribution.this.domain_name
}
output "cluster_security_group" {
  value = module.eks.cluster_primary_security_group_id
}