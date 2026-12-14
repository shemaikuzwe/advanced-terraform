module "staging" {
  source = "./environment"
  name = "initech-staging"
  db_port = 5432
  ts_key = var.ts_key
  github_repository = "https://github.com/shemaikuzwe/advanced-terraform"
}
