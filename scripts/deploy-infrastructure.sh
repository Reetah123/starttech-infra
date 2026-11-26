#!/usr/bin/env bash
# Creates the Terraform state bucket (first run only), then provisions
# the infrastructure.
# Usage: TF_STATE_BUCKET=starttech-tfstate-<your-account-id> ./scripts/deploy-infrastructure.sh
set -euo pipefail

: "${TF_STATE_BUCKET:?Set TF_STATE_BUCKET to the name of your Terraform state bucket}"
REGION="eu-west-1"   # must match the backend region in terraform/main.tf

# 1. State bucket (created once, outside Terraform)
if aws s3api head-bucket --bucket "$TF_STATE_BUCKET" 2>/dev/null; then
  echo "State bucket $TF_STATE_BUCKET already exists"
else
  echo "Creating state bucket $TF_STATE_BUCKET"
  aws s3api create-bucket --bucket "$TF_STATE_BUCKET" --region "$REGION" \
    --create-bucket-configuration LocationConstraint="$REGION"
  aws s3api put-bucket-versioning --bucket "$TF_STATE_BUCKET" \
    --versioning-configuration Status=Enabled
  aws s3api put-public-access-block --bucket "$TF_STATE_BUCKET" \
    --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
fi

# 2. Terraform
cd "$(dirname "$0")/../terraform"
terraform init -input=false -backend-config="bucket=${TF_STATE_BUCKET}"
terraform fmt -recursive
terraform validate
terraform apply

# 3. Show the values you need for the application repo
terraform output
