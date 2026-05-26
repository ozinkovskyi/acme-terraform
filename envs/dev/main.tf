terraform {
  backend "s3" {
    bucket         = "acme-tf-state-dev"
    key            = "platform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "acme-tf-locks-dev"
    encrypt        = true
  }
}

module "network" {
  source = "../../modules/network"
  env    = "dev"
  cidr   = "10.10.0.0/16"
  azs    = ["us-east-1a", "us-east-1b", "us-east-1c"]
  private_subnets = ["10.10.1.0/24", "10.10.2.0/24", "10.10.3.0/24"]
  public_subnets  = ["10.10.101.0/24", "10.10.102.0/24", "10.10.103.0/24"]
}

module "eks" {
  source                 = "../../modules/eks"
  env                    = "dev"
  subnet_ids             = module.network.private_subnet_ids
  kubernetes_version     = "1.30"
  endpoint_public_access = true # dev only — prod is private-only
  desired_size           = 2
  min_size               = 1
  max_size               = 4
  instance_types         = ["t3.medium"]
}

module "rds" {
  source                  = "../../modules/rds"
  env                     = "dev"
  vpc_id                  = module.network.vpc_id
  subnet_ids              = module.network.private_subnet_ids
  allowed_security_groups = [] # populated by k8s service-account-bound SG, set later
  instance_class          = "db.t4g.small"
  allocated_storage       = 20
}
