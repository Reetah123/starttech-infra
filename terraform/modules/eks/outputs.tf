output "cluster_name" {
  value = aws_eks_cluster.main.name
}

output "node_security_group_id" {
  description = "Security group attached to the managed worker nodes"
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}

output "alb_dns_name" {
  value = aws_lb.backend.dns_name
}
