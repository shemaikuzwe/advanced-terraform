variable "name" {
  description = "environment name(dev,prod)"
  type = string
}
variable "db_port" {
  description = "database port"
  type = number
  default = 5432
}