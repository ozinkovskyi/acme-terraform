variable "env" { type = string }
variable "subnet_ids" { type = list(string) }
variable "kubernetes_version" {
  type    = string
  default = "1.30"
}
variable "endpoint_public_access" {
  type    = bool
  default = false
}
variable "desired_size" { type = number }
variable "min_size" { type = number }
variable "max_size" { type = number }
variable "instance_types" {
  type    = list(string)
  default = ["m5.large"]
}
