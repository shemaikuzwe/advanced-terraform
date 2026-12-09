output "cluster_arn" {
  value = module.ecs_cluster.arn
  type = string
}
output "load_balancer_arn" {
  value =aws_lb.this.arn
}
