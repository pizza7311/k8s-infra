provider "aws" {
  region = "ap-northeast-2" # 서울 리전
}

terraform {
  backend "s3" {
    bucket         = "pizza7311-terraform-state"
    key            = "k8s-infra/terraform.tfstate"
    region         = "ap-northeast-2"
    dynamodb_table = "terraform-lock"
    encrypt        = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.35.1"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "3.0.1"
    }
  }

}


module "network" {
  source = "../../modules/vpc"
}

module "kubernetes" {
  source              = "../../modules/eks"
  vpc_id              = module.network.vpc_id
  subnet_ids          = module.network.public_subnets
  github_deployer_arn = var.github_deployer_arn
}
