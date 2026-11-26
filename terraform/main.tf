terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Remote state: local runs and GitHub Actions share the same state file.
  # The bucket name is passed at init time:
  #   terraform init -backend-config="bucket=<your-state-bucket>"
  backend "s3" {
    key          = "starttech/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = "starttech"
      ManagedBy = "terraform"
    }
  }
}

# modules

module "networking" {
  source = "./modules/networking"

  project_name         = var.project_name
  cluster_name         = var.cluster_name
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

module "eks" {
  source = "./modules/eks"

  project_name       = var.project_name
  cluster_name       = var.cluster_name
  cluster_version    = var.cluster_version
  vpc_id             = module.networking.vpc_id
  public_subnet_ids  = module.networking.public_subnet_ids
  private_subnet_ids = module.networking.private_subnet_ids
  node_instance_type = var.node_instance_type
  node_desired_size  = var.node_desired_size
  node_min_size      = var.node_min_size
  node_max_size      = var.node_max_size
  backend_node_port  = var.backend_node_port
}

module "storage" {
  source = "./modules/storage"

  project_name = var.project_name
}

module "database" {
  source = "./modules/database"

  project_name               = var.project_name
  vpc_id                     = module.networking.vpc_id
  private_subnet_ids         = module.networking.private_subnet_ids
  eks_node_security_group_id = module.eks.node_security_group_id
  redis_node_type            = var.redis_node_type
}

module "cdn" {
  source = "./modules/cdn"

  project_name                   = var.project_name
  s3_bucket_id                   = module.storage.frontend_bucket_id
  s3_bucket_arn                  = module.storage.frontend_bucket_arn
  s3_bucket_regional_domain_name = module.storage.frontend_bucket_regional_domain_name
  alb_dns_name                   = module.eks.alb_dns_name
}

#  grader IAM user
# Read-only user for the grader. Its access key and console
# password are created by hand in the console (see README), so no secrets
# end up in the Terraform state.

resource "aws_iam_user" "grader" {
  name = "start-tech-grader"
}

resource "aws_iam_user_policy" "grader_read_only" {
  name = "start-tech-grader-read-only"
  user = aws_iam_user.grader.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "GraderReadOnlyS3"
        Effect   = "Allow"
        Action   = ["s3:ListAllMyBuckets", "s3:GetBucketPublicAccessBlock", "s3:ListBucket"]
        Resource = "*"
      },
      {
        Sid      = "GraderReadOnlyCloudFront"
        Effect   = "Allow"
        Action   = ["cloudfront:ListDistributions", "cloudfront:GetDistributionConfig"]
        Resource = "*"
      },
      {
        Sid      = "GraderReadOnlyEKS"
        Effect   = "Allow"
        Action   = ["eks:DescribeCluster", "eks:ListNodegroups", "eks:DescribeNodegroup"]
        Resource = "*"
      },
      {
        Sid      = "GraderReadOnlyElastiCache"
        Effect   = "Allow"
        Action   = ["elasticache:DescribeCacheClusters"]
        Resource = "*"
      }
    ]
  })
}
