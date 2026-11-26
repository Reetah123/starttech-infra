variable "project_name" {
  description = "Prefix used for resource names"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for the cache subnet group"
  type        = list(string)
}

variable "eks_node_security_group_id" {
  description = "Security group of the EKS worker nodes (allowed to reach Redis)"
  type        = string
}

variable "redis_node_type" {
  description = "ElastiCache node type"
  type        = string
}
