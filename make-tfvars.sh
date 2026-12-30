#!/usr/bin/env bash
# Writes terraform.tfvars from your current CLI logins.
# Usage: bash make-tfvars.sh YOUR_AWS_PROFILE
set -euo pipefail

PROFILE="${1:?Usage: bash make-tfvars.sh YOUR_AWS_PROFILE}"
if [ -f terraform.tfvars ]; then
  echo "terraform.tfvars already exists; not overwriting it." >&2
  exit 1
fi

aws sts get-caller-identity --profile "$PROFILE" >/dev/null
AZ_SUB=$(az account show --query id -o tsv | tr -d '\r')
GCP_PROJECT=$(gcloud config get-value project 2>/dev/null | tr -d '\r')
if [ -z "$AZ_SUB" ]; then echo "No Azure subscription selected." >&2; exit 1; fi
if [ -z "$GCP_PROJECT" ] || [ "$GCP_PROJECT" = "(unset)" ]; then
  echo "No GCP project selected." >&2; exit 1
fi

SUFFIX=$(printf '%04x%04x' "$RANDOM" "$RANDOM")

cat > terraform.tfvars <<EOF
aws_region      = "us-east-2"
aws_profile     = "$PROFILE"
aws_bucket_name = "tf-aws-lab-$SUFFIX"

azure_subscription_id      = "$AZ_SUB"
azure_location             = "eastus"
azure_storage_account_name = "tfmclab$SUFFIX"

gcp_project_id  = "$GCP_PROJECT"
gcp_region      = "us-central1"
gcp_bucket_name = "tf-gcp-lab-$SUFFIX"
EOF
echo "Wrote terraform.tfvars (suffix: $SUFFIX)"
