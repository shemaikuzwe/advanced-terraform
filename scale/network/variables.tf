variable "name" {
  type = string
  description = "name of the network"
}
variable "db_port" {
  type = number
  default = 4532
}

variable "cidr" {
  type = string
  description = "cidr block for the vpc"
  default = "10.0.0.0/16"
}

variable "azs" {
  description = "list of azs"
  type = list(string)
}