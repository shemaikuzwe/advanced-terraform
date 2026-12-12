output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}
output "cluster_name" {
  value = module.eks.cluster_name
}
output "cf_domain_name" {
  value = aws_cloudfront_distribution.this.domain_name
}