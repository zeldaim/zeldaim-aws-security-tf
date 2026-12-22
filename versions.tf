terraform {
  required_version = ">= 1.5"
  required_providers {
    aws    = { source = "hashicorp/aws", version = "~> 5.0" }
    random = { source = "hashicorp/random", version = "~> 3.5" }
  }
}

provider "aws" {
  region = var.region

  # 실제 배포에서는 아래 3줄을 false 로(또는 지우고) 쓴다. 계정 없이 plan 만 검증할 때만 true.
  skip_credentials_validation = var.offline_plan
  skip_requesting_account_id  = var.offline_plan
  skip_metadata_api_check     = var.offline_plan

  default_tags {
    tags = { Project = var.name, ManagedBy = "terraform" }
  }
}
