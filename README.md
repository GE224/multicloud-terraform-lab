# Multi-Cloud Storage with Terraform (AWS, Azure, GCP)

One Terraform project that provisions private storage in three clouds, then changes it, detects drift and tears it all down.

I built this as a hands-on lab, working from a training guide and running it in my own AWS, Azure and GCP accounts. The resources have since been destroyed.

## Architecture

```mermaid
flowchart LR
    TF["Terraform<br/>one codebase, one state file"]
    TF --> AWS["AWS us-east-2<br/>S3 bucket"]
    TF --> AZ["Azure eastus<br/>Resource group + storage account"]
    TF --> GCP["GCP us-central1<br/>Cloud Storage bucket"]
```

| Cloud | Resources | Settings |
|---|---|---|
| AWS | S3 bucket, public access block, encryption, versioning | All public access blocked, AES-256, versioning on |
| Azure | Resource group, storage account | Standard LRS, TLS 1.2 minimum, public blob access off |
| GCP | Cloud Storage bucket | Uniform access, public access prevention enforced |

7 Terraform resources in total: 4 AWS, 2 Azure, 1 GCP.

## What I did

### 1. Planned and applied

![Plan showing 7 to add](screenshots/04-plan.png)
![Apply complete, 7 added](screenshots/05-apply.png)

### 2. Checked each cloud with its own CLI

I didn't rely on Terraform's word for it. I confirmed the settings with `aws`, `az` and `gcloud`.

![AWS settings](screenshots/07-verify-aws.png)
![Azure settings](screenshots/07-verify-azure.png)
![GCP settings](screenshots/07-verify-gcp.png)

### 3. Made a change through code

Adding one tag in `main.tf` updated the bucket in place and left the other six resources alone.

![Plan showing 1 to change](screenshots/11-tag-change-plan.png)

### 4. Caught and fixed drift

I added a `ManualChange` tag outside Terraform. The next plan found it, and an apply removed it.

![Drift detected](screenshots/12-drift-detected.png)
![No changes after the fix](screenshots/13-drift-fixed-no-changes.png)

### 5. Destroyed everything and confirmed it

![Resources no longer found](screenshots/14-destroy-verified.png)

## Problems I hit

| Problem | Cause | Fix |
|---|---|---|
| Google default credentials not found | `gcloud auth login` signs in the CLI only. Terraform uses Application Default Credentials. | `gcloud auth application-default login` |
| AWS session expired, and the login type was newer than the provider | `aws login` gives temporary sessions, and this lab pins version 5 of the AWS provider, released before that feature | Signed in again and added a second profile that uses `credential_process` to pass the session to Terraform |
| First drift test showed no changes | The manual tag had never been saved to the bucket | Checked the real tags with `get-bucket-tagging`, then added it with the AWS CLI |

## Security

- No credentials in the code. Each provider uses a local CLI login.
- State, saved plans and `terraform.tfvars` are git-ignored, because they can hold keys and account details.
- `.terraform.lock.hcl` is committed so everyone gets the same provider versions.
- Account, subscription and tenant IDs are covered in the screenshots.

## Run it yourself

You need Terraform 1.6 or later, the AWS, Azure and Google Cloud CLIs, and an account in each cloud.

```bash
source env.sh
bash make-tfvars.sh YOUR_AWS_PROFILE   # writes terraform.tfvars
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
terraform destroy                      # when you're done
```

[RUNBOOK.md](RUNBOOK.md) has every step. The storage is empty, so the cost should be close to zero, but destroy it when you finish.

## What I would add for a team

- Remote state with encryption and locking, instead of a local file
- A module for each cloud, so the storage can be reused
- A pipeline that runs `plan` on pull requests and `apply` after approval
