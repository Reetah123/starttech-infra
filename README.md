# starttech-infra

Terraform for the StartTech platform on AWS:

| Module | What it creates |
|---|---|
| `networking` | VPC `starttech-vpc` (10.0.0.0/16), 2 public + 2 private subnets, IGW, NAT gateway, route tables, Load Balancer Controller subnet tags |
| `eks` | EKS cluster `starttech-cluster` (1.34), managed node group `starttech-node-group` (2 x t3.medium), IAM roles, ALB that forwards to the backend NodePort |
| `storage` | Private S3 bucket `starttech-frontend-bucket-<account-id>`, ECR repo `starttech-backend-api` |
| `cdn` | One CloudFront distribution: `S3-Frontend` (default, OAC) and `ALB-Backend` (`/api/*`, no caching), SPA error pages |
| `database` | ElastiCache Redis `starttech-redis` (cache.t3.micro), reachable only from EKS nodes |

Plus the read-only IAM user `start-tech-grader`.

## Prerequisites
- AWS account and an IAM user with admin rights (used locally AND in GitHub Actions)
- AWS CLI v2, Terraform >= 1.10, kubectl

## Deploy (first time, from your machine)
```bash
aws configure                       # keys of your deploy IAM user, region eu-west-1
export TF_STATE_BUCKET=starttech-tfstate-<your-account-id>
./scripts/deploy-infrastructure.sh  # creates the state bucket, then terraform apply
```

## CI/CD
`.github/workflows/infrastructure-deploy.yml` runs on every push to `main` that changes `terraform/`:
`fmt -check` -> `validate` -> `plan` -> `apply -auto-approve`.

Repository secrets: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `TF_STATE_BUCKET`.

## Teardown
```bash
cd terraform && terraform destroy
aws s3 rb s3://$TF_STATE_BUCKET --force   # optional: delete the state bucket last
```
