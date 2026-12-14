terraform {
  required_providers {
    aws={
      source = "hashicorp/aws",
      version = "~> 6.0"
    }
  }
  # backend "s3" {
  #   bucket = "initech-staging-terraform-state"
  #   region = "us-east-1"
  #   key = "initech/terraform.tfstate"
  # }
}
provider "aws" {
  region = local.region
  default_tags {
    tags = local.tags
  }
}