
terraform {
  backend "s3" {
    bucket = "terraform-state-bucket-21321312"
    key = "ekscluster/terraform/state"
    region = "us-east-1"
  }
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "5.85.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}
