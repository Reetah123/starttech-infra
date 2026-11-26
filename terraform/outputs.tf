output "vpc_id" {
  description = "ID of the VPC"
  value       = module.networking.vpc_id
}

output "nat_public_ip" {
  description = "Public IP of the NAT Gateway (add this to MongoDB Atlas Network Access)"
  value       = module.networking.nat_public_ip
}

output "eks_cluster_name" {
  description = "Name of the EKS cluster"
  value       = module.eks.cluster_name
}

output "alb_dns_name" {
  description = "DNS name of the backend Application Load Balancer"
  value       = module.eks.alb_dns_name
}

output "ecr_repository_url" {
  description = "URL of the ECR repository for the backend image"
  value       = module.storage.ecr_repository_url
}

output "frontend_bucket_name" {
  description = "S3 bucket that hosts the React build"
  value       = module.storage.frontend_bucket_id
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID (used for cache invalidation)"
  value       = module.cdn.distribution_id
}

output "cloudfront_domain_name" {
  description = "CloudFront domain of the application"
  value       = module.cdn.domain_name
}

output "redis_endpoint" {
  description = "ElastiCache Redis endpoint (used as REDIS_HOST)"
  value       = module.database.redis_endpoint
}
