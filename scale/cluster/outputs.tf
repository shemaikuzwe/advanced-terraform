# output "cf_domain_name" {
#   value = aws_cloudfront_distribution.this.domain_name
# }
output "cluster_arn" {
  value = module.ecs_cluster.arn
  type = string
}
output "lb_lister_arn" {
  value =aws_lb_listener.http.arn
}

output "lb_dns_name" {
  value = aws_lb.this.dns_name
}