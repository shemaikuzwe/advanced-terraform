variable "cluster_arn" {
  type = string
}
variable "name" {
  type = string
}
variable "vpc_id" {}
variable "port" {}
variable "lb_listener_arn" {}
variable "subnet_ids" {
  type = list(string)
}
variable "security_group_name" {
  
}