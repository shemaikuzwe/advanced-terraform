module "staging" {
  source                          = "./environment"
  name                            = "initech-staging"
  db_port                         = 5432
  ts_key                          = var.ts_key
  #settings/actions/oidc-configuration
  github_repository_subject_claim = "repo:shemaikuzwe@130182097/advanced-terraform@1491823726:ref:refs/heads/main"
}
