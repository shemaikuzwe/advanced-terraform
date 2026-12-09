variable "name" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "security_groups" {
  type = list(string)
}

variable "subnets" {
  type = list(string)
}

variable "security_group_name" {
  type = string
}
variable "lb_port" {
  type = number
  default = 80
}