# GUVI Project 03 — AWS Infrastructure Automation Using Terraform & GitHub Actions

Automate AWS infrastructure provisioning with reusable Terraform modules and a GitHub Actions pipeline that plans changes, stores a reviewable plan artifact, waits for authorized approval, applies the approved plan, prints outputs, and validates the web server.

## Architecture

```mermaid
flowchart TD
    A[GitHub Push] --> B[GitHub Actions]
    B --> C[Terraform fmt]
    C --> D[Terraform init]
    D --> E[Terraform validate]
    E --> F[Terraform plan]
    F --> G[Plan Artifact]
    G --> H{Production Environment Approval}
    H -->|Approved| I[Terraform apply]
    I --> J[AWS VPC and Subnets]
    I --> K[EC2 and Elastic IP]
    I --> L[Secure S3 Bucket]
    I --> M[IAM Role and Instance Profile]
    K --> N[Nginx Landing Page]
    I --> O[Terraform Outputs]
    O --> P[HTTP Infrastructure Validation]
```

## Resources provisioned

- VPC, two public subnets in separate availability zones, Internet Gateway, route table and associations
- Security Group allowing HTTP only (no inbound SSH rule)
- EC2 Amazon Linux 2023 web server, bootstrapped with Nginx using User Data
- Elastic IP attached to EC2
- S3 application bucket with versioning, AES-256 encryption, ownership controls and public access block
- IAM role and instance profile for EC2
- Encrypted S3 remote Terraform state with native S3 lockfile (`use_lockfile = true`)

## Repository layout

```text
.
├── .github/workflows/terraform.yml
├── modules/
│   ├── networking/
│   └── compute/
├── terraform-state-bootstrap/
├── main.tf
├── variables.tf
├── outputs.tf
├── providers.tf
├── versions.tf
├── backend.hcl.example
├── terraform.tfvars.example
├── .gitignore
└── README.md
```

## Important security notes

- GitHub Actions authenticates to AWS through GitHub OIDC; do not store AWS access keys in GitHub.
- The EC2 role intentionally has no extra AWS permissions because the web server does not need AWS API access.
- The Security Group has no SSH ingress rule. Use AWS Systems Manager only if you later add the required SSM permissions and configuration.
- The state bucket and application bucket block public access and enable encryption. State bucket versioning is enabled.
- Never commit `.tfstate`, `.tfstate.*`, `.tfplan`, local `.tfvars`, credentials, or the generated `backend.hcl`.
- The application bucket name is derived from the AWS account ID and region; S3 bucket names must be globally unique.

## Prerequisites

- AWS account with permission to create VPC, EC2, EIP, S3, IAM and OIDC resources
- GitHub repository
- Terraform >= 1.10
- AWS CLI and Git
- GitHub Actions OIDC IAM role configured for this repository

## Step 1 — Bootstrap the remote-state bucket

The bootstrap stack uses local state only for the one-time creation of the remote-state bucket. Run it from a trusted local machine with an AWS CLI profile already authenticated. Do not put access keys in this repository.

```bash
cd terraform-state-bootstrap
terraform init
terraform fmt -check
terraform validate
terraform plan -var="state_bucket_name=YOUR-GLOBALLY-UNIQUE-STATE-BUCKET"
terraform apply -var="state_bucket_name=YOUR-GLOBALLY-UNIQUE-STATE-BUCKET"
```

Record the output bucket name. The bucket has versioning, encryption, public-access blocking and `prevent_destroy`.

## Step 2 — Configure the root backend locally (optional)

From the repository root, copy `backend.hcl.example` to `backend.hcl`, replace the bucket name, then initialize:

```bash
cp backend.hcl.example backend.hcl
terraform init -backend-config=backend.hcl
```

`backend.hcl` is ignored by Git. Terraform 1.10+ uses the S3 backend's native lockfile (`use_lockfile = true`).

## Step 3 — Configure GitHub Actions AWS OIDC

Create an IAM OIDC identity provider for `token.actions.githubusercontent.com` if your AWS account does not already have one. Create an IAM role trusted only by your repository and branch, for example:

- Audience: `sts.amazonaws.com`
- Subject: `repo:YOUR_GITHUB_OWNER/YOUR_REPOSITORY:ref:refs/heads/main`
- Permissions: only the AWS actions required to manage this project's VPC, EC2, EIP, S3 application bucket, IAM role/profile and remote-state bucket objects/lockfile.

Add these repository settings:

**Settings → Secrets and variables → Actions → Secrets**
- `AWS_ROLE_ARN`: ARN of the GitHub Actions OIDC role

**Settings → Secrets and variables → Actions → Variables**
- `AWS_REGION`: `ap-south-1`
- `TF_STATE_BUCKET`: exact remote-state bucket name created in Step 1

Do not use long-lived AWS access keys in GitHub.

## Step 4 — Configure manual approval

In GitHub, open **Settings → Environments → New environment**, create an environment named exactly `production`, and configure **Required reviewers**. The `apply` job uses this environment and pauses before Terraform Apply until an authorized reviewer approves it.

## Step 5 — Push and run

```bash
git add .
git commit -m "feat: automate AWS infrastructure with Terraform"
git push origin main
```

A push to `main` triggers Format → Init → Validate → Plan → Plan Artifact. The Apply job waits for `production` environment approval. After approval, it downloads and applies the exact saved plan, prints outputs and checks the HTTP landing page.

## Terraform outputs

The pipeline prints:

- `vpc_id`
- `ec2_instance_id`
- `elastic_ip`
- `application_url`
- `s3_bucket_name`
- `public_subnet_ids`
- `iam_role_name`
- `security_group_id`

## Cost and cleanup

This project uses a small `t3.micro` instance and does not create a NAT Gateway. AWS charges may still apply for EC2, EBS, Elastic IP/public IPv4, S3 and data transfer. Check current regional pricing and your Free Tier/credits before applying.

When the project is no longer required, review the resources and run `terraform destroy` from the root with the same backend and variables. The state bucket is separate and protected with `prevent_destroy`; delete it only after the root stack is destroyed and the state is no longer needed.

## GUVI evidence checklist

- [ ] GitHub repository and project structure
- [ ] Terraform root files and Networking/Compute modules
- [ ] Remote-state S3 bucket, versioning, encryption and lockfile configuration
- [ ] `.gitignore` showing state exclusions
- [ ] GitHub Actions Format, Init and Validate logs
- [ ] Terraform Plan and downloadable plan artifact
- [ ] `production` environment approval pending/approved evidence
- [ ] Successful Terraform Apply and Terraform Outputs logs
- [ ] AWS Console: VPC, two subnets, IGW, route table, Security Group
- [ ] AWS Console: EC2 running, Elastic IP, IAM role/profile
- [ ] AWS Console: S3 versioning, encryption and public-access block
- [ ] Browser showing the custom landing page through the Elastic IP

**Do not mark the project complete until each applicable item is verified with actual evidence.**
