# Terraform AWS Web Server

[![Terraform](https://github.com/MComSA-OE/terraform-aws-web-server/actions/workflows/terraform.yml/badge.svg)](https://github.com/MComSA-OE/terraform-aws-web-server/actions/workflows/terraform.yml)
![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.5-844FBA?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-EC2%20%7C%20VPC%20%7C%20IAM%20%7C%20SSM-FF9900?logo=amazonwebservices&logoColor=white)
![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)

Infrastructure as Code that deploys a **secure, production-style web server on AWS** with a single `terraform apply`.

Instead of clicking through the AWS console, the whole environment (network, firewall rules, permissions and server) is defined in code, reviewed in Git and recreated identically in minutes.

## 🏗️ Architecture

```mermaid
flowchart LR
    user([Internet users]) -->|HTTP / HTTPS| igw[Internet Gateway]
    admin([Administrator]) -->|aws ssm start-session| ssm[AWS Systems Manager]

    subgraph vpc[VPC 10.0.0.0/16]
        subgraph subnet[Public subnet 10.0.1.0/24]
            ec2[EC2 Ubuntu 24.04<br/>Apache web server]
        end
    end

    igw --> sg{{Security group<br/>80, 443 open}}
    sg --> ec2
    ssm -.->|IAM instance profile| ec2
```

## ✨ What it creates

| Component | Details |
|---|---|
| **Network** | VPC with DNS support, public subnet, internet gateway and route table |
| **Security group** | HTTP and HTTPS from anywhere, SSH **only** from CIDRs you list (none by default), all outbound allowed |
| **IAM** | Role and instance profile with `AmazonSSMManagedInstanceCore`, for shell access without SSH keys |
| **EC2** | Latest Ubuntu 24.04 LTS AMI, Apache installed and configured by a `user_data` bootstrap script |

### Security by default

- **No open SSH port:** admin access goes through AWS Systems Manager Session Manager
- **IMDSv2 required:** protects instance credentials against SSRF attacks
- **Encrypted root volume** (gp3)
- **Consistent tagging:** every resource gets Project, Environment and ManagedBy tags through `default_tags`
- **Input validation:** the environment must be `dev`, `staging` or `prod`
- **CI:** every push runs `terraform fmt -check` and `terraform validate`

## 📋 Requirements

- [Terraform](https://developer.hashicorp.com/terraform/install) 1.5 or newer
- An AWS account and credentials configured for the AWS CLI (`aws configure`)
- [Session Manager plugin](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html) for the AWS CLI, to open a shell on the server

## 🚀 Quick start

~~~bash
git clone https://github.com/MComSA-OE/terraform-aws-web-server.git
cd terraform-aws-web-server

cp terraform.tfvars.example terraform.tfvars   # adjust the values

terraform init
terraform plan
terraform apply
~~~

When the apply finishes, Terraform prints the outputs:

~~~text
website_url         = "http://ec2-3-120-0-1.eu-central-1.compute.amazonaws.com"
ssm_connect_command = "aws ssm start-session --target i-0abc123... --region eu-central-1"
~~~

Open the URL in a browser, or run the SSM command to get a shell on the server.

To remove everything and stop paying for it:

~~~bash
terraform destroy
~~~

> 💰 With the default `t3.micro` instance this stays inside or close to the AWS Free Tier. Run `terraform destroy` when you are done.

## ⚙️ Variables

| Variable | Default | Description |
|---|---|---|
| `aws_region` | `eu-central-1` | AWS region |
| `project_name` | `web-server` | Prefix for all resource names |
| `environment` | `dev` | `dev`, `staging` or `prod` |
| `vpc_cidr` | `10.0.0.0/16` | VPC CIDR block |
| `public_subnet_cidr` | `10.0.1.0/24` | Public subnet CIDR block |
| `instance_type` | `t3.micro` | EC2 instance type |
| `root_volume_size` | `20` | Root volume size in GB |
| `ssh_allowed_cidrs` | `[]` | CIDRs allowed to use SSH. Empty means SSM only |
| `key_name` | `null` | Existing EC2 key pair, only needed for SSH |

## 📁 Project structure

~~~text
terraform-aws-web-server/
├── .github/workflows/terraform.yml   # CI: fmt + validate
├── versions.tf                       # Terraform and provider versions, default tags
├── variables.tf                      # inputs with defaults and validation
├── main.tf                           # network, security group, IAM and EC2
├── outputs.tf                        # URL, IP and SSM command
├── user_data.sh                      # first-boot bootstrap script
└── terraform.tfvars.example
~~~

## 🗺️ Roadmap

- [ ] Remote state in S3 with DynamoDB locking
- [ ] Application Load Balancer with HTTPS (ACM certificate)
- [ ] Auto Scaling Group across two availability zones
- [ ] Security scanning with Checkov or Trivy in CI
- [ ] Split into reusable modules (network, compute)

## 👤 Author

**Shai Madar** · IT & DevOps Engineer
[LinkedIn](https://www.linkedin.com/in/shai-madar) · [Email](mailto:shai@mcomsa.email)
