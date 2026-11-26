variable "project_name" {
  description = "Prefix used for resource names"
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name (used in subnet tags)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the public subnets"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for the private subnets"
  type        = list(string)
}
