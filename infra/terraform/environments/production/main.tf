provider "aws" {
  region = var.aws_region
}

module "networking" {
  source = "../../modules/networking"

  project_name       = var.project_name
  aws_region         = var.aws_region
  cidr_block         = "10.40.0.0/16"
  availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

module "eks" {
  source = "../../modules/eks"

  project_name            = var.project_name
  aws_region              = var.aws_region
  vpc_id                  = module.networking.vpc_id
  subnet_ids              = module.networking.public_subnet_ids
  cluster_version         = "1.30"
  node_group_desired_size = 3
  node_group_min_size     = 2
  node_group_max_size     = 6
  instance_type           = "t3.large"
}
