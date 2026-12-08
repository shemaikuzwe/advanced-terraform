module "staging" {
  source = "./environment"
  name = "initech-staging"
  db_port = 4511 #localstack default port 
}