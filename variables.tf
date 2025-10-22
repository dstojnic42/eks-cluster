

locals {
  vpc_cidr = "10.20.0.0/16"
  vpc_name = "Sandbox5"
  availability_zones = {
    "us-east-1a": 0
    "us-east-1b": 1
    "us-east-1c": 2
  }
  public_subnet_cidrs = {
    for az, index in local.availability_zones :
    az => cidrsubnet(local.vpc_cidr, 4, index)
  }
  private_subnet_cidrs = {
    for az, index in local.availability_zones :
    az => cidrsubnet(local.vpc_cidr, 4, 15 - index)
  }
  cluster_name = "Sandbox5"
}

output "public_subnet_cidrs" {
  value = local.public_subnet_cidrs
}

output "private_subnet_cidrs" {
  value = local.private_subnet_cidrs
}