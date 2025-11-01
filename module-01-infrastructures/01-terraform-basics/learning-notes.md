# Terraform Basics - Learning Notes

## Table of Contents
1. [AWS CLI Profile Management](#aws-cli-profile-management)
2. [AWS Region Configuration](#aws-region-configuration)
3. [AWS EC2 Commands](#aws-ec2-commands)
4. [Terraform Workflow](#terraform-workflow)
5. [AMI Selection](#ami-selection)

---

## AWS CLI Profile Management

### Check Active AWS Profile
```bash
# Show current configuration and active profile
aws configure list

# Check AWS_PROFILE environment variable
echo $AWS_PROFILE

# Verify current profile identity
aws sts get-caller-identity
```

### Run Commands with Specific Profile
```bash
# Using --profile flag
aws s3 ls --profile profile-name

# Set profile for entire session
export AWS_PROFILE=profile-name

# Unset profile
unset AWS_PROFILE
```

### Remove AWS Profile
```bash
# Edit credentials file
nano ~/.aws/credentials

# Edit config file
nano ~/.aws/config

# Or use sed to remove (macOS)
sed -i '' '/\[profile-name\]/,/^$/d' ~/.aws/credentials
sed -i '' '/\[profile profile-name\]/,/^$/d' ~/.aws/config
```

---

## AWS Region Configuration

### Change AWS Region
```bash
# Use --region flag with commands
aws s3 ls --region us-west-2

# Set region for current session
export AWS_DEFAULT_REGION=us-west-2

# Configure region for specific profile
aws configure set region ap-southeast-1 --profile mramadhanrh

# Verify current region
aws configure get region
echo $AWS_DEFAULT_REGION
```

### Common AWS Regions
- `us-east-1` - US East (N. Virginia)
- `us-west-2` - US West (Oregon)
- `ap-southeast-1` - Asia Pacific (Singapore)
- `eu-west-1` - Europe (Ireland)

---

## AWS EC2 Commands

### List EC2 Instances
```bash
# Basic list
aws ec2 describe-instances

# With table format
aws ec2 describe-instances --output table

# Show specific details
aws ec2 describe-instances \
  --query 'Reservations[*].Instances[*].[InstanceId,State.Name,InstanceType,Tags[?Key==`Name`].Value|[0]]' \
  --output table

# List only running instances
aws ec2 describe-instances \
  --filters "Name=instance-state-name,Values=running" \
  --output table

# With specific region and profile
aws ec2 describe-instances --region ap-southeast-1 --profile mramadhanrh
```

### Other EC2 Resources
```bash
# List security groups
aws ec2 describe-security-groups

# List VPCs
aws ec2 describe-vpcs

# List subnets
aws ec2 describe-subnets

# List key pairs
aws ec2 describe-key-pairs

# List volumes
aws ec2 describe-volumes

# List AMIs (owned by you)
aws ec2 describe-images --owners self
```

---

## Terraform Workflow

### Prerequisites
Ensure your `provider.tf` is configured:
```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.19.0"
    }
  }
}

provider "aws" {
  region  = "ap-southeast-1"
  profile = "mramadhanrh"
}
```

### Initialize Terraform
```bash
# Initialize working directory (run this first)
terraform init

# This will:
# - Download required providers
# - Initialize backend
# - Prepare working directory
```

### Terraform Plan
```bash
# Preview changes without applying
terraform plan

# Save plan to file
terraform plan -out=tfplan

# Show saved plan
terraform show tfplan
```

**What it does:**
- Shows what resources will be created, modified, or destroyed
- Validates configuration
- Does NOT make any changes to infrastructure
- Good for review before applying changes

### Terraform Apply
```bash
# Apply changes (will prompt for confirmation)
terraform apply

# Apply with auto-approve (skip confirmation)
terraform apply -auto-approve

# Apply saved plan
terraform apply tfplan

# Apply with specific variable file
terraform apply -var-file="prod.tfvars"
```

**What it does:**
- Creates/modifies/destroys infrastructure
- Updates state file
- Shows output values
- Requires confirmation unless `-auto-approve` is used

### Terraform Destroy
```bash
# Destroy all resources (will prompt for confirmation)
terraform destroy

# Destroy with auto-approve
terraform destroy -auto-approve

# Destroy specific resource
terraform destroy -target=aws_instance.my_vm

# Preview what will be destroyed
terraform plan -destroy
```

**What it does:**
- Removes all resources defined in configuration
- Updates state file
- Irreversible operation (unless you have backups)

### Other Useful Commands
```bash
# Format code
terraform fmt

# Validate configuration
terraform validate

# Show current state
terraform show

# List resources in state
terraform state list

# Show specific resource
terraform state show aws_instance.my_vm

# View outputs
terraform output

# Refresh state
terraform refresh
```

### Typical Workflow
```bash
# 1. Initialize (first time only)
terraform init

# 2. Format and validate
terraform fmt
terraform validate

# 3. Plan changes
terraform plan

# 4. Apply changes
terraform apply

# 5. Verify
terraform show
aws ec2 describe-instances --profile mramadhanrh --region ap-southeast-1

# 6. When done, destroy
terraform destroy
```

---

## AMI Selection

### Recommended AMIs for ap-southeast-1 (Singapore)

#### Amazon Linux 2023 (Latest - Recommended)
```hcl
ami = "ami-0df7a207adb9748c7"
```

#### Amazon Linux 2
```hcl
ami = "ami-0464f90f5928bccb8"
```

#### Ubuntu 22.04 LTS
```hcl
ami = "ami-0c802847a7dd848c0"
```

#### Ubuntu 20.04 LTS
```hcl
ami = "ami-0c55b159cbfafe1f0"
```

### Dynamic AMI Selection (Best Practice)
```hcl
# Get latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

resource "aws_instance" "my_vm" {
  ami           = data.aws_ami.amazon_linux_2023.id
  instance_type = "t2.micro"

  tags = {
    Name = "MyFirstEC2Instance"
  }
}
```

### Benefits of Dynamic AMI Selection
- Always uses latest version
- No need to update AMI ID manually
- Works across regions
- Ensures security patches

---

## Folder Naming Structure for Learning Resources

### Recommended Structure: Sequential + Technology + Topic
```
01-terraform-ec2-deployment
02-terraform-s3-static-website
03-ansible-server-configuration
04-kubernetes-nginx-deployment
```

### Alternative: Category Prefix + Sequential
```
terraform-01-ec2-deployment
terraform-02-vpc-networking
aws-01-iam-roles
aws-02-lambda-functions
```

### Best Practices
- Use lowercase with hyphens (`-`)
- Keep names descriptive but concise
- Include technology/tool name
- Use sequential numbers for learning order
- Avoid special characters and spaces

---

## Quick Reference

### AWS Profile Commands
```bash
export AWS_PROFILE=mramadhanrh
export AWS_DEFAULT_REGION=ap-southeast-1
aws sts get-caller-identity
```

### Terraform Quick Commands
```bash
terraform init
terraform plan
terraform apply
terraform destroy
terraform state list
```

### EC2 Instance Check
```bash
aws ec2 describe-instances --region ap-southeast-1 --profile mramadhanrh \
  --query 'Reservations[*].Instances[*].[InstanceId,State.Name,Tags[?Key==`Name`].Value|[0]]' \
  --output table
```