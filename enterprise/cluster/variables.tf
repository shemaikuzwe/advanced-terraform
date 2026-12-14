variable "name" {
  type = string
  description = "Name of the cluster"
}

variable "private_subnets" {
  
}
variable "vpc_id" {
}
variable "security_group_ids" {
  default = [ ]
  type = list(string)
}
variable "db_secret_arn" {}
variable "s3_bucket_arn" {}
variable "deploy_role_arn" {}