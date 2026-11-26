variable "project_name" {
  description = "Prefix used for resource names"
  type        = string
}

variable "s3_bucket_id" {
  description = "Frontend bucket name"
  type        = string
}

variable "s3_bucket_arn" {
  description = "Frontend bucket ARN"
  type        = string
}

variable "s3_bucket_regional_domain_name" {
  description = "Frontend bucket regional domain name"
  type        = string
}

variable "alb_dns_name" {
  description = "DNS name of the backend ALB"
  type        = string
}
