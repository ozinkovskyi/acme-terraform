terraform {
  backend "s3" {
    bucket         = "acme-tf-state-staging"
    key            = "platform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "acme-tf-locks-staging"
    encrypt        = true
  }
}

module "network" {
  source = "../../modules/network"
  env    = "staging"
  cidr   = "10.20.0.0/16"
  azs    = ["us-east-1a", "us-east-1b", "us-east-1c"]
  private_subnets = ["10.20.1.0/24", "10.20.2.0/24", "10.20.3.0/24"]
  public_subnets  = ["10.20.101.0/24", "10.20.102.0/24", "10.20.103.0/24"]
}

module "eks" {
  source                 = "../../modules/eks"
  env                    = "staging"
  subnet_ids             = module.network.private_subnet_ids
  kubernetes_version     = "1.30"
  endpoint_public_access = false
  desired_size           = 3
  min_size               = 2
  max_size               = 6
  instance_types         = ["m5.large"]
}

module "rds" {
  source                  = "../../modules/rds"
  env                     = "staging"
  vpc_id                  = module.network.vpc_id
  subnet_ids              = module.network.private_subnet_ids
  allowed_security_groups = []
  instance_class          = "db.t4g.large"
  allocated_storage       = 100
}
