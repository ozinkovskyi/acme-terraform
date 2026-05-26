variable "env" {
  type        = string
  description = "Environment name (dev/staging/prod)"
}

variable "cidr" {
  type        = string
  description = "VPC CIDR block"
}

variable "azs" {
  type        = list(string)
  description = "Availability zones"
}

variable "private_subnets" {
  type        = list(string)
  description = "CIDRs for private subnets (one per AZ)"
}

variable "public_subnets" {
  type        = list(string)
  description = "CIDRs for public subnets (one per AZ)"
}
