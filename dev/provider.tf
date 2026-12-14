terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
  backend "s3" {
    bucket = "production-devops-tfstate-class-2026"
    key    = "dev/terraform.tfstate"
    region = "ap-south-1"
  }
}

provider "aws" {
  region = var.provider_region
  default_tags {
    tags = {
      project     = var.project_name
      environment = var.env_name

    }
  }

}