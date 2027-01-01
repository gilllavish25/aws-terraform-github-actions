
# GUVI Project 03 — AWS Infrastructure Automation Using Terraform & GitHub Actions

Automate AWS infrastructure provisioning with reusable Terraform modules and a GitHub Actions pipeline that formats, initializes, validates, plans, uploads a reviewable plan artifact, waits for authorized approval, applies the approved plan, prints outputs, and validates the deployed infrastructure.

## Architecture

```mermaid
flowchart TD
    A[GitHub Push to main] --> B[GitHub Actions]
    B --> C[Terraform Format]
    C --> D[Terraform Init]
    D --> E[Terraform Validate]
    E --> F[Terraform Plan]
    F --> G[Plan Artifact]
    G --> H{Production Environment Approval}
    H -->|Approved| I[Terraform Apply]
    I --> J[VPC and Public Subnets]
    I --> K[EC2 and Elastic IP]
    I --> L[Secure Application S3 Bucket]
    I --> M[IAM Role and Instance Profile]
    K --> N[Nginx Landing Page]
    I --> O[Terraform Outputs]
    O --> P[AWS Infrastructure Validation]
    P --> Q[Working Application URL]
```

## Resources provisioned

- VPC with two public subnets in separate availability zones.
- Internet Gateway, public route table and subnet associations.
- Security Group allowing HTTP traffic only, with no inbound SSH rule.
- Amazon Linux 2023 EC2 web server configured using Terraform User Data.
- Elastic IP associated with the EC2 instance.
- Application S3 bucket with versioning, AES-256 encryption, ownership controls and public access protection.
- IAM role and instance profile for EC2.
- Encrypted S3 remote Terraform state with native S3 lockfile (`use_lockfile = true`).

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

- GitHub Actions authenticates to AWS through GitHub OIDC. No long-lived AWS access keys are stored in GitHub.
- The EC2 IAM role has no additional AWS permissions because the Nginx web server does not need AWS API access.
- The Security Group has no SSH ingress rule.
- The remote-state bucket has versioning, AES-256 encryption and all four S3 public-access-block settings enabled.
- The application bucket is configured through Terraform with versioning, encryption, ownership controls and public-access protection.
- Never commit `.tfstate`, `.tfstate.*`, `.tfplan`, local `.tfvars`, credentials or the generated `backend.hcl`.
- The application bucket name is derived from the AWS account ID and region to provide a globally unique name.
- The GitHub Actions IAM role is restricted to the Project 03 GitHub repository through OIDC trust conditions.

## Prerequisites

- AWS account with appropriate permissions for VPC, EC2, EIP, S3 and IAM.
- GitHub repository.
- Terraform version 1.10 or later.
- AWS CLI and Git.
- GitHub Actions OIDC IAM role configured for the repository.
- GitHub repository secrets and variables configured as described below.

## Step 1 — Remote-state S3 bucket

Terraform requires a remote-state bucket to exist before initializing the S3 backend.

For this deployment, the remote-state bucket was created manually through Amazon S3 before configuring the Terraform backend.

**Remote-state bucket:**

```text
guvi-project03-tfstate-416651950443-ap-south-1-an
```

The following settings were verified in AWS:

- Bucket versioning: Enabled.
- Default encryption: SSE-S3 (AES256).
- Block Public Access: All four settings enabled.
- Object ownership: ACLs disabled.

The `terraform-state-bootstrap` directory is included as an optional Terraform-based bootstrap configuration for a new environment. Do not run its apply operation against the already existing bucket unless the bucket has first been imported into its bootstrap Terraform state.

## Step 2 — Configure the Terraform remote backend

The repository includes `backend.hcl.example` with the backend configuration for this deployment.

```hcl
bucket       = "guvi-project03-tfstate-416651950443-ap-south-1-an"
key          = "project03/terraform.tfstate"
region       = "ap-south-1"
encrypt      = true
use_lockfile = true
```

For local initialization, copy the example file to `backend.hcl` and initialize Terraform:

```bash
cp backend.hcl.example backend.hcl
terraform init -backend-config=backend.hcl
```

The generated `backend.hcl` is excluded from Git.

Terraform 1.10 or later supports native S3 state locking through `use_lockfile = true`. The state and lock file are stored in the configured S3 bucket.

## Step 3 — Configure GitHub Actions AWS OIDC

The GitHub Actions deployment uses OpenID Connect rather than permanent AWS access keys.

The AWS OIDC provider is:

```text
token.actions.githubusercontent.com
```

The GitHub Actions IAM role is:

```text
GitHubActions-Terraform-Project03
```

The trust policy restricts access to the following exact repository subjects:

```text
repo:gilllavish25/aws-terraform-github-actions:ref:refs/heads/main
repo:gilllavish25/aws-terraform-github-actions:environment:production
```

The OIDC audience is:

```text
sts.amazonaws.com
```

The IAM permissions policy is:

```text
GUVI-Project03-Terraform-Permissions
```

It provides permissions for the Terraform deployment resources, remote-state bucket and infrastructure validation.

Configure the following GitHub repository settings.

**Settings → Secrets and variables → Actions → Secrets**

| Name | Value |
|---|---|
| `AWS_ROLE_ARN` | ARN of `GitHubActions-Terraform-Project03` |

**Settings → Secrets and variables → Actions → Variables**

| Name | Value |
|---|---|
| `AWS_REGION` | `ap-south-1` |
| `TF_STATE_BUCKET` | `guvi-project03-tfstate-416651950443-ap-south-1-an` |

Do not store AWS access keys or secret access keys in GitHub.

## Step 4 — Configure manual approval

The GitHub repository uses an environment named:

```text
production
```

Configure the environment under:

**Repository Settings → Environments → production**

Deployment protection settings:

- Required reviewers: `gilllavish25`
- Prevent self-review: Disabled.
- Administrator bypass: Disabled.

The GitHub Actions `apply` job uses this environment. Terraform Apply must wait for the required environment approval before executing.

## Step 5 — GitHub Actions deployment

The workflow file is:

```text
.github/workflows/terraform.yml
```

The workflow runs automatically when changes are pushed to the `main` branch. It also supports manual execution through `workflow_dispatch`.

The workflow contains these stages:

1. Checkout.
2. Terraform Format.
3. Terraform Init.
4. Terraform Validate.
5. Terraform Plan.
6. Upload Terraform Plan as Artifact.
7. Manual Approval through the production environment.
8. Terraform Apply using the saved plan.
9. Terraform Outputs.
10. Infrastructure Validation.

The plan artifact is retained for five days.

The Apply job downloads the plan generated by the Plan job and applies that saved plan after approval.

## Step 6 — Terraform outputs

The workflow displays the important deployment outputs:

- `vpc_id`
- `ec2_instance_id`
- `elastic_ip`
- `application_url`
- `s3_bucket_name`
- `public_subnet_ids`
- `iam_role_name`
- `security_group_id`

These outputs provide the information needed to verify the deployed infrastructure and application endpoint.

## Step 7 — Infrastructure validation

After Terraform Apply, the workflow validates:

- VPC exists and is available.
- Exactly two public subnets exist in separate availability zones.
- Internet Gateway is attached to the VPC.
- Public route table has the required subnet associations and Internet Gateway route.
- Security Group has HTTP-only ingress.
- EC2 instance is running and has the expected instance profile.
- Elastic IP is associated with the EC2 instance.
- IAM role and instance profile exist.
- Application S3 bucket has versioning enabled.
- Application S3 bucket uses AES256 encryption.
- All four public-access-block settings are enabled.
- S3 ownership controls are configured.
- Terraform outputs are present.
- Application URL matches the Elastic IP.
- Nginx landing page responds and contains the expected Project 03 title.

The final browser evidence must show the application accessible through its Elastic IP.

## Cost and cleanup

The project uses a small `t3.micro` EC2 instance and does not create a NAT Gateway.

AWS charges may apply for EC2, EBS, Elastic IP/public IPv4, S3 storage and data transfer. Review the current AWS regional pricing and available credits before deployment.

When the project is no longer required:

1. Review the infrastructure and Terraform state.
2. Run `terraform destroy` from the root project using the same backend and variables.
3. Empty the application S3 bucket if it contains objects, because the bucket is configured with `force_destroy = false`.
4. Verify that the root infrastructure has been destroyed.
5. Delete the remote-state bucket separately, only after the Terraform state and lock file are no longer needed.

The current remote-state bucket was created manually. It is not currently managed by the `terraform-state-bootstrap` Terraform state.

## GUVI evidence checklist

- [ ] GitHub repository and project structure.
- [ ] Terraform root configuration files.
- [ ] Networking and Compute reusable modules.
- [ ] Terraform variables and outputs.
- [ ] Remote-state S3 bucket.
- [ ] S3 versioning, encryption and public-access protection evidence.
- [ ] Backend configuration with native state locking.
- [ ] `.gitignore` showing Terraform state and plan exclusions.
- [ ] EC2 IAM role and instance profile evidence.
- [ ] Security Group configuration evidence.
- [ ] EC2 User Data configuration.
- [ ] GitHub Actions workflow YAML.
- [ ] Terraform Format, Init and Validate logs.
- [ ] Terraform Plan execution and downloadable plan artifact.
- [ ] Production environment manual approval evidence.
- [ ] Successful Terraform Apply logs.
- [ ] Terraform Outputs evidence.
- [ ] VPC, two public subnets, Internet Gateway and route-table evidence.
- [ ] Running EC2 instance and associated Elastic IP evidence.
- [ ] Application S3 configuration evidence.
- [ ] IAM role and Security Group validation evidence.
- [ ] Browser screenshot of the working landing page through the Elastic IP.
- [ ] Final application URL.

**Project completion must only be declared after all applicable GUVI requirements have been successfully verified with actual execution results and evidence.**
