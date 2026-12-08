variable "db_name" {
  type = string
  description = "name of the database"
}
variable "db_user" {
  type = string
  description = "database user"
  default = "postgres"
}

variable "name" {
  description = "name of RDS instance"
  type = string
}
variable "database_security_group" {
  type = string
}
variable "database_subnet_name" {
  type = string
}
variable "db_port" {
  type = number
  default = 4532
}