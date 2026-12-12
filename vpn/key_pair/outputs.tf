output "private_key_pem" {
  value = aws_key_pair.key_pair.key_name
}
