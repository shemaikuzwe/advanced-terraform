variable "name" {
  description = "environment name(dev,prod)"
  type = string
}
variable "db_port" {
  description = "database port"
  type = number
  default = 5432
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
  type = string
}
variable "ts_key" {
  description = "tailscale bastion host auth token"
  type = string
}
variable "github_repository_subject_claim" {
  
}