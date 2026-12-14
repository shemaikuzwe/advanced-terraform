module "staging" {
  source = "./environment"
  name = "initech-staging"

  github_repository_subject_claim = "repo:shemaikuzwe@130182097/advanced-terraform@1491823726:ref:refs/heads/main"
}
