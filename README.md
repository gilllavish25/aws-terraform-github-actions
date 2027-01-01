
<div align="center">

# ☁️ AWS Infrastructure Automation
### Terraform · GitHub Actions · AWS · DevOps

**Infrastructure as Code | Automated CI/CD | Cloud Infrastructure | Continuous Deployment**

[![Terraform](https://img.shields.io/badge/Terraform-1.10.5-7B42BC?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-ap--south--1-FF9900?logo=amazonaws&logoColor=white)](https://aws.amazon.com/)
[![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-CI%2FCD-2088FF?logo=githubactions&logoColor=white)](https://github.com/features/actions)
[![Amazon EC2](https://img.shields.io/badge/Amazon_EC2-Deployed-FF9900?logo=amazonec2&logoColor=white)](https://aws.amazon.com/ec2/)
[![Deployment](https://img.shields.io/badge/Deployment-Successful-2ea44f)](http://43.205.14.97/)

<br/>

## 🚀 Live Application

# [🌐 Visit Live Application](http://43.205.14.97/)

**http://43.205.14.97/**

A custom Nginx landing page deployed on Amazon EC2 using Terraform and GitHub Actions.

<br/>

**Developed by [Lavish Gill](https://github.com/gilllavish25)**

[GitHub Profile](https://github.com/gilllavish25) · [Source Code](https://github.com/gilllavish25/aws-terraform-github-actions)

</div>

---

## 📌 Project Overview

This project demonstrates automated AWS infrastructure provisioning using **Terraform** and an approval-controlled CI/CD pipeline using **GitHub Actions**.

The infrastructure is defined as reusable Terraform modules and deployed into AWS. GitHub Actions automates the Terraform lifecycle, including formatting, initialization, validation, planning, artifact storage, manual approval, application and infrastructure verification.

A custom Nginx landing page is hosted on an Amazon Linux 2023 EC2 instance and exposed publicly through an Elastic IP.

The objective is to demonstrate practical DevOps capabilities, Infrastructure as Code, cloud networking, automated deployment, remote state management and AWS security fundamentals.

## 🌐 Live Deployment

| Deployment Detail | Value |
|---|---|
| Application URL | [http://43.205.14.97/](http://43.205.14.97/) |
| AWS Region | Asia Pacific (Mumbai) — `ap-south-1` |
| EC2 Instance Type | `t3.micro` |
| EC2 Instance ID | `i-0a3dcfe1818a6d049` |
| Elastic IP | `43.205.14.97` |
| VPC ID | `vpc-0864355a9e3203472` |
| Security Group | `sg-0b3e907a37cfec420` |
| Application S3 Bucket | `guvi-project03-416651950443-ap-south-1` |
| EC2 IAM Role | `guvi-project03-dev-ec2-role` |

> **Note:** The deployed website currently uses HTTP. HTTPS/TLS has not been configured.

---

## 🏗️ System Architecture

The following diagram illustrates the infrastructure deployment and automation workflow.

```mermaid
flowchart TD
    A[Developer] --> B[GitHub Repository]
    B --> C[GitHub Actions]
    C --> D[Terraform Format]
    D --> E[Terraform Init]
    E --> F[Terraform Validate]
    F --> G[Terraform Plan]
    G --> H[Plan Artifact]
    H --> I{Production Approval}
    I -->|Approved| J[Terraform Apply]

    J --> K[AWS Infrastructure]

    K --> L[VPC]
    K --> M[Two Public Subnets]
    K --> N[Internet Gateway]
    K --> O[Security Group]
    K --> P[EC2 Instance]
    K --> Q[Elastic IP]
    K --> R[Application S3 Bucket]
    K --> S[IAM Role and Instance Profile]

    P --> T[Nginx Web Server]
    Q --> U[Public Application URL]
    T --> U
    J --> V[Terraform Outputs]
    V --> W[Infrastructure Validation]
```

### AWS Networking Architecture

| Component | Configuration |
|---|---|
| VPC CIDR | `10.30.0.0/16` |
| Public Subnet 1 | `10.30.1.0/24` |
| Availability Zone 1 | `ap-south-1a` |
| Public Subnet 2 | `10.30.2.0/24` |
| Availability Zone 2 | `ap-south-1b` |
| Internet Gateway | Attached to project VPC |
| Public Route Table | Routes internet traffic through IGW |
| Inbound Web Traffic | TCP port 80 |
| SSH Access | No inbound SSH rule |

### Public Subnet Details

| Subnet | Subnet ID | Availability Zone |
|---|---|---|
| Public Subnet 1 | `subnet-0050c03a7b661510a` | `ap-south-1a` |
| Public Subnet 2 | `subnet-0e8ee13143f4244af` | `ap-south-1b` |

The EC2 web server is deployed in the first public subnet.

---

## ⚙️ Technologies Used

| Technology | Purpose |
|---|---|
| Terraform | Infrastructure as Code |
| AWS VPC | Network isolation |
| AWS EC2 | Application hosting |
| AWS S3 | Application storage and remote Terraform state |
| AWS IAM | Identity and access management |
| AWS Elastic IP | Static public IPv4 address |
| AWS Security Groups | Network traffic control |
| GitHub Actions | CI/CD automation |
| GitHub OIDC | Secure AWS authentication |
| Amazon Linux 2023 | EC2 operating system |
| Nginx | Web server |
| HCL | Terraform configuration language |
| PowerShell | Local administration and verification |

---

## 🧩 Terraform Infrastructure Modules

The project follows a modular Terraform architecture to keep infrastructure configuration reusable and maintainable.

### 1. Networking Module

Location: `modules/networking/`

Responsible for:

- VPC creation.
- Two public subnet creation across separate Availability Zones.
- Internet Gateway configuration.
- Public route table creation.
- Route table associations.
- Web Security Group configuration.

### 2. Compute Module

Location: `modules/compute/`

Responsible for:

- Amazon Linux 2023 AMI selection.
- EC2 instance provisioning.
- EC2 User Data configuration.
- Nginx installation and startup.
- IAM role and instance profile creation.
- Elastic IP allocation and association.
- Encrypted EBS root volume.
- IMDSv2 enforcement.

---

## 🔄 CI/CD Pipeline — GitHub Actions

The GitHub Actions workflow is located at:

`.github/workflows/terraform.yml`

The pipeline automates the Terraform deployment lifecycle.

| Stage | Description |
|---|---|
| Checkout | Retrieves repository source code |
| Format | Checks Terraform formatting |
| Init | Initializes Terraform and remote backend |
| Validate | Validates Terraform configuration |
| Plan | Generates an execution plan |
| Artifact | Uploads the saved Terraform plan |
| Approval | Waits for production environment approval |
| Apply | Applies the approved saved plan |
| Outputs | Displays deployment information |
| Validation | Verifies AWS resources and website availability |

### Deployment Approval

The pipeline uses a GitHub environment named `production`.

The Apply job waits for the configured reviewer approval before applying infrastructure changes.

The saved Terraform plan is uploaded as a GitHub Actions artifact with five-day retention.

### AWS Authentication with OIDC

GitHub Actions authenticates with AWS using OpenID Connect.

This avoids storing long-lived AWS access keys in GitHub repository secrets.

The IAM trust policy restricts access to the designated repository and the authorized GitHub deployment contexts.

---

## 🔐 Security Implementation

Security is incorporated into the infrastructure design.

**AWS Identity and Access Management**
- Dedicated IAM role and instance profile for EC2.
- Restricted IAM permissions for GitHub Actions.
- `iam:PassRole` restricted to the project EC2 role and EC2 service.
- GitHub OIDC authentication instead of permanent AWS access keys.

**Network Security**
- HTTP ingress on TCP port 80.
- No inbound SSH rule.
- Public traffic routed through the Internet Gateway.

**EC2 Security**
- IMDSv2 required.
- Encrypted gp3 root volume.
- Automatic termination of the root volume with the EC2 instance.
- Nginx installed through automated User Data.

**S3 Security**
- Server-side encryption with AES256.
- Versioning enabled.
- All four S3 Block Public Access settings enabled.
- Bucket ownership enforced with ACLs disabled.

**Terraform State Security**
- Remote state stored in Amazon S3.
- Backend encryption enabled.
- Native S3 lockfile enabled through `use_lockfile = true`.
- State files and sensitive local configuration excluded from Git.

---

## 📂 Repository Structure

```text
aws-terraform-github-actions/
│
├── .github/
│   └── workflows/
│       └── terraform.yml
│
├── modules/
│   ├── networking/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── compute/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
├── terraform-state-bootstrap/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── .terraform.lock.hcl
│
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

---

## 📤 Terraform Outputs

Terraform exposes the deployment information through root outputs.

```hcl
output "vpc_id"
output "ec2_instance_id"
output "elastic_ip"
output "application_url"
output "s3_bucket_name"
output "public_subnet_ids"
output "iam_role_name"
output "security_group_id"
```

These outputs are displayed in the GitHub Actions deployment logs.

---

## 🛠️ Running the Project Locally

### Prerequisites

- AWS account.
- AWS CLI configured with appropriate permissions.
- Terraform 1.10.5 or compatible supported version.
- Git.
- GitHub repository with AWS OIDC configuration.

### Step 1 — Clone the repository

```bash
git clone https://github.com/gilllavish25/aws-terraform-github-actions.git

cd aws-terraform-github-actions
```

### Step 2 — Configure the backend

Copy the example backend file:

```powershell
Copy-Item backend.hcl.example backend.hcl
```

The example already contains this deployment's remote-state bucket configuration. The generated `backend.hcl` is excluded from Git.

### Step 3 — Initialize Terraform

```bash
terraform init -backend-config=backend.hcl
```

### Step 4 — Format and validate

```bash
terraform fmt -check -recursive

terraform validate
```

### Step 5 — Review the Terraform plan

```bash
terraform plan
```

For the automated deployment, use the GitHub Actions workflow so the saved plan is reviewed and approved before Terraform Apply.

---

## 💰 Cost Considerations

This deployment uses a small `t3.micro` EC2 instance and does not create a NAT Gateway.

AWS charges may apply for:

- EC2 instance runtime.
- EBS storage.
- Elastic IP/public IPv4.
- S3 storage and requests.
- Data transfer.

Review current AWS pricing, account credits and billing before leaving resources running.

### Cleanup

When the infrastructure is no longer needed:

1. Review Terraform state and resources.
2. Run `terraform destroy` from the root configuration using the same backend and variables.
3. Empty the application S3 bucket first if it contains objects, because `force_destroy` is disabled.
4. Verify that the project infrastructure has been destroyed.
5. Delete the separately created remote-state bucket only after the state and lock data are no longer required.

The remote-state bucket was created manually and is not managed by the optional bootstrap Terraform state.

---

<div align="center">

## 👨‍💻 About the Author

**Lavish Gill**

Aspiring DevOps Engineer | Cloud & Infrastructure Automation

Interested in building reliable, secure and automated cloud infrastructure using modern DevOps tools and practices.

[![GitHub](https://img.shields.io/badge/GitHub-gilllavish25-181717?logo=github)](https://github.com/gilllavish25)

[View GitHub Profile](https://github.com/gilllavish25)

---

### 🚀 Built with Terraform and AWS

**Infrastructure as Code · Automation · Cloud Engineering · CI/CD**

[🌐 Live Application](http://43.205.14.97/) · [📁 Source Repository](https://github.com/gilllavish25/aws-terraform-github-actions)

</div>
