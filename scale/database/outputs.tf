output "db_secret_arn" {
  value = module.this.db_instance_master_user_secret_arn
}

output "db_host" {
  value = module.this.db_instance_address
}

output "db_port" {
  value = module.this.db_instance_port
}

output "db_name" {
  value = module.this.db_instance_name
}