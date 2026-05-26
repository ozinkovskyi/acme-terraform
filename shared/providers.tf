provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = "acme-workflow"
      ManagedBy = "terraform"
      Env       = var.env
    }
  }
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "env" {
  type = string
}
