module "staging" {
  source = "./environment"
  name = "initech-staging"
  db_port = 5432  
}