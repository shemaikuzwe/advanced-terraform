output "publicIp" {
  type = string
  value = module.ec2_instance.public_ip
}
output "arn" {
  type = string
  value = module.ec2_instance.arn
}

output "db_endpoint" {
  value = module.db.db_instance_endpoint   # host:port
}
output "db_port" {
  value = module.db.db_instance_port
}

output "bucket_name" {
  value = module.s3_bucket.s3_bucket_id
}

output "db_secret_arn" {
  value = module.db.db_instance_master_user_secret_arn
}
