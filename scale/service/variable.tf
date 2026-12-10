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

variable "security_group_id" {
  type = string
}
variable "image" {
  default = "public.ecr.aws/aws-containers/ecsdemo-frontend:776fd50"
}
variable "configs" {
  default = {}
  type    = map(string)
}
variable "secrets" {
  default = []
  type    = list(string)
}
variable "db_secret_arn" {
}
variable "s3_bucket_arn" {
  
}
