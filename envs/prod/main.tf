terraform {
  backend "s3" {
    bucket         = "acme-tf-state-prod"
    key            = "platform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "acme-tf-locks-prod"
    encrypt        = true
  }
}

module "network" {
  source = "../../modules/network"
  env    = "prod"
  cidr   = "10.30.0.0/16"
  azs    = ["us-east-1a", "us-east-1b", "us-east-1c"]
  private_subnets = ["10.30.1.0/24", "10.30.2.0/24", "10.30.3.0/24"]
  public_subnets  = ["10.30.101.0/24", "10.30.102.0/24", "10.30.103.0/24"]
}

module "eks" {
  source                 = "../../modules/eks"
  env                    = "prod"
  subnet_ids             = module.network.private_subnet_ids
  kubernetes_version     = "1.30"
  endpoint_public_access = false # private-only in prod
  desired_size           = 6
  min_size               = 3
  max_size               = 12
  instance_types         = ["m5.large"]
}

module "rds" {
  source                  = "../../modules/rds"
  env                     = "prod"
  vpc_id                  = module.network.vpc_id
  subnet_ids              = module.network.private_subnet_ids
  allowed_security_groups = []
  instance_class          = "db.r6g.xlarge"
  allocated_storage       = 200
  max_allocated_storage   = 2000
}
