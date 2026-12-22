terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

provider "aws" {
  region = "eu-west-2"
}

terraform {
 backend "s3" {
  bucket       = "devsecops-state-634188077338-eu-west-2-an"
  key          = "devsecops/terraform.tfstate"
  region       = "eu-west-2"
  use_lockfile = true
 }
}
