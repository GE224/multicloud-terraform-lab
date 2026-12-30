# Project 6 runbook: AWS + Azure + GCP with Terraform

Run everything from this folder in a bash terminal (Git Bash, WSL, macOS or Linux).
In each new terminal, run `source env.sh` first.

## Phase 1 - Tools and logins

Terraform uses the logins your CLIs already have, so no keys go in the code.

```bash
source env.sh
terraform -version
aws --version
az version
gcloud version

aws configure list-profiles
aws sts get-caller-identity --profile YOUR_AWS_PROFILE

az login
az account show --output table

gcloud auth login
gcloud config set project YOUR_GCP_PROJECT_ID
gcloud auth application-default login
gcloud services enable storage.googleapis.com
```

`gcloud auth login` signs in the CLI. `application-default login` is the one Terraform uses. You need both.

Screenshots: `01-tool-versions.png`, `02-cloud-logins.png` (hide account IDs, subscription IDs and emails)

## Phase 2 - Your values

This writes `terraform.tfvars` with your subscription, project and one random suffix for all three names.

```bash
bash make-tfvars.sh YOUR_AWS_PROFILE
cat terraform.tfvars
```

## Phase 3 - Init and validate

`init` downloads the three providers. `validate` checks the code without contacting the clouds.

```bash
terraform init
terraform fmt -recursive
terraform validate
```

Screenshot: `03-init-validate.png`

## Phase 4 - Plan

Shows what will change before anything does. Expect `7 to add, 0 to change, 0 to destroy`: 4 AWS, 2 Azure, 1 GCP.

```bash
terraform plan -out=tfplan
```

Screenshot: `04-plan.png`

## Phase 5 - Apply

Runs exactly the plan you saved, so there is no `yes` prompt.

```bash
terraform apply tfplan
terraform output
terraform state list
```

If one cloud fails, delete nothing. Fix the cause, then plan and apply again; state remembers what was already built.

Screenshots: `05-apply.png`, `06-outputs-state.png`

## Phase 6 - Verify outside Terraform

```bash
AWS_BUCKET=$(terraform output -raw aws_bucket_name)
AZ_SA=$(terraform output -raw azure_storage_account)
GCP_BUCKET=$(terraform output -raw gcp_bucket_name)
P=YOUR_AWS_PROFILE

aws s3api get-public-access-block --bucket "$AWS_BUCKET" --profile "$P"
aws s3api get-bucket-encryption --bucket "$AWS_BUCKET" --profile "$P"
aws s3api get-bucket-versioning --bucket "$AWS_BUCKET" --profile "$P"

az storage account show --name "$AZ_SA" --resource-group rg-tf-multicloud-lab \
  --query "{Name:name,Location:location,TLS:minimumTlsVersion,Replication:sku.name,PublicBlob:allowBlobPublicAccess}" \
  --output table

gcloud storage buckets describe "gs://$GCP_BUCKET"
```

Screenshots: `07-verify-cli.png`, `08-aws-console.png`, `09-azure-portal.png`, `10-gcp-console.png`

## Phase 7 - Change something through Terraform

In `main.tf`, add this line to the tags of `aws_s3_bucket.primary`:

```hcl
CostCenter  = "Training"
```

```bash
terraform plan     # expect 0 to add, 1 to change, 0 to destroy
terraform apply    # type yes
```

Screenshot: `11-tag-change.png`

## Phase 8 - Drift

In the AWS console, open the bucket > Properties > Tags and add `ManualChange` = `Test`. Then:

```bash
terraform plan     # proposes removing ManualChange
terraform apply    # type yes
terraform plan     # No changes
```

Use the console here. `aws s3api put-bucket-tagging` replaces every tag on the bucket, not just one.

Screenshots: `12-drift-detected.png`, `13-drift-fixed.png`

## Phase 9 - Destroy

```bash
terraform plan -destroy
terraform destroy  # type yes; expect 7 destroyed
terraform state list
az group exists --name rg-tf-multicloud-lab   # false
```

If you uploaded test files, empty the buckets first, including old versions in S3.
Check all three consoles too.

Screenshot: `14-destroy.png`

## Before pushing to GitHub

```bash
git status --short
```

`terraform.tfvars`, `terraform.tfstate` and `tfplan` must not appear. Do commit `.terraform.lock.hcl`: it pins the provider versions.
The state file holds the Azure storage account keys in plain text, so keep it private.
