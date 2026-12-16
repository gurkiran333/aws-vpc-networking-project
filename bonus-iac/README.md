# Bonus: Infrastructure as Code (CloudFormation and Terraform)

Create and delete the [Three-Tier VPC project](../projects/three-tier-vpc/README.md) with **one command** instead of clicking in the Console.

Both versions create the same thing:

| Resource | Details |
|---|---|
| VPC | `10.0.0.0/16` |
| Subnets | **Two AZs**, three tiers each: public `10.0.1.0/24` + `10.0.11.0/24`, private `10.0.2.0/24` + `10.0.12.0/24`, db `10.0.3.0/24` + `10.0.13.0/24` |
| Internet Gateway | attached to the VPC |
| Route tables | `public-rt` (route to IGW), `private-rt` (local only) |
| Security groups | `web-sg`, `app-sg`, `db-sg` (each tier only trusts the tier before it) |
| S3 Gateway Endpoint | attached to `private-rt` |

## Why this is cost-safe
- Only free networking resources are created.
- **No EC2, no NAT Gateway, no Elastic IP, no Interface Endpoints.**
- The public subnet does **not** auto-assign public IPv4 addresses.

## Before you start
1. Install the [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) and run `aws configure` with an **IAM user** (do not use root access keys).
2. Find your public IP and use it as `x.x.x.x/32` for SSH rules.
3. Read [docs/cost-safety.md](../docs/cost-safety.md).

## Option A: CloudFormation
```bash
cd bonus-iac/cloudformation

# Create
aws cloudformation deploy \
  --template-file three-tier-vpc.yaml \
  --stack-name three-tier-vpc \
  --parameter-overrides MyIpCidr=203.0.113.10/32 \
  --region ap-south-1

# Check the outputs
aws cloudformation describe-stacks --stack-name three-tier-vpc --region ap-south-1 --query "Stacks[0].Outputs"

# Delete everything
aws cloudformation delete-stack --stack-name three-tier-vpc --region ap-south-1
```

## Option B: Terraform
Install [Terraform](https://developer.hashicorp.com/terraform/install) first.

```bash
cd bonus-iac/terraform

terraform init
terraform plan  -var="my_ip_cidr=203.0.113.10/32"
terraform apply -var="my_ip_cidr=203.0.113.10/32"

# Delete everything
terraform destroy -var="my_ip_cidr=203.0.113.10/32"
```

## Verify
In the Console, open **VPC** in the same region and check: the VPC, 6 subnets (3 per AZ), `public-rt` with `0.0.0.0/0` to the IGW, `private-rt` with the S3 prefix list route, and the 3 security groups.

## Cleanup checklist
- [ ] `delete-stack` finished (status `DELETE_COMPLETE`) or `terraform destroy` finished
- [ ] No VPC named `three-tier-vpc` remains in the region
- [ ] Do not commit `terraform.tfstate` or `.tfvars` files (already in `.gitignore`)

## Multi-AZ note
Subnets, route tables and security groups are free, so the two-AZ layout costs nothing. See [Single AZ vs Multi-AZ](../docs/single-vs-multi-az.md). No servers are created, so there is no compute cost.

## What to learn from this
- **Infrastructure as Code** makes networking repeatable and reviewable.
- CloudFormation is AWS-native. Terraform works across many clouds.
- `destroy` and `delete-stack` make cleanup safe and fast, which is great for billing-sensitive accounts.
