# VPC (Virtual Private Cloud)  
**🟢 Free (hands-on)**

> **In one line:** Your own private, isolated network inside AWS. Almost every AWS project starts here.

## What is it?
A VPC is your own private network inside AWS. You choose its IP range (CIDR block) and decide who can enter or leave. Every AWS region already has a *default VPC*, but real projects create their own.

## Why does it exist?
Without a VPC, every customer's servers would sit on one big shared network. A VPC gives you a logically isolated section of AWS where **you** decide the IP range, how traffic is routed, and who is allowed in or out. Think of it as renting a floor in a large office building and deciding where the doors, walls and locks go.

## When should you use it?
- You run servers, containers or databases (EC2, ECS/EKS, RDS) on AWS.
- You want separate networks for dev, test and production.
- Compliance or security rules require network isolation.
- You plan to connect to an office network (VPN) or to other VPCs later.

## When should you NOT use it?
- Fully serverless projects (S3, Lambda, DynamoDB only) do not need you to design a VPC.
- Quick one-off experiments can use the **default VPC**, but never use it for production.

## Key benefits
- Full control over IP ranges, subnets, routing and firewalls.
- Strong isolation between workloads and between environments.
- Layered security (security groups, NACLs, flow logs).
- The VPC itself is **free**.
- Connects to on-premises networks and other VPCs.

## Key concepts
| Term | Meaning |
|---|---|
| **CIDR block** | The IP range of the VPC, for example `10.0.0.0/16` (65,536 addresses). Allowed sizes: `/16` (big) to `/28` (tiny). |
| **Default VPC** | A ready-made VPC (`172.31.0.0/16`) that exists in every region. Good for quick tests only. |
| **Main route table** | Created automatically with every VPC. Explained in module 03. |
| **DNS resolution / DNS hostnames** | Two VPC switches. Keep both ON so instances get DNS names and can resolve AWS service names. |
| **Region scope** | A VPC lives in **one region** and spans **all AZs** of that region. |

## Real-world example
Every company that runs servers on AWS starts with a VPC. It separates the dev, test and production environments from each other.

**Scenario:** A startup launches an online store. It creates `prod-vpc` (`10.0.0.0/16`) and `dev-vpc` (`10.1.0.0/16`). The ranges do not overlap, so the two VPCs can be connected later without renumbering anything.

## Diagram
```mermaid
flowchart TB
  R["AWS Region"] --> V["VPC 10.0.0.0/16"]
  V --> A["Availability Zone A"]
  V --> B["Availability Zone B"]
  V --> RT["Main Route Table"]
  V --> SG["Default Security Group"]
  V --> NACL["Default Network ACL"]
```

## How it works
1. You pick a CIDR block, for example `10.0.0.0/16` (about 65,000 IPs).
2. AWS creates the VPC and automatically adds a main route table, a default security group and a default network ACL.
3. You split the VPC into subnets (next module).
4. Nothing can reach the internet yet. A VPC is private until you attach an Internet Gateway.

## Hands-on steps (AWS Console)
**Before you start:** An AWS account, and a region selected in the top-right corner of the Console. This repo uses **Asia Pacific (Mumbai) `ap-south-1`**. Stay in the same region for all modules.

1. Sign in to the AWS Console and set the region (top-right) to **Asia Pacific (Mumbai) ap-south-1**.
2. In the top search bar type **VPC** and open the VPC dashboard.
3. In the left menu click **Your VPCs**, then **Create VPC**.
4. Under *Resources to create* choose **VPC only**.
   - Do **not** choose *VPC and more*. That wizard can create NAT Gateways, which cost money.
5. Fill in the form:
   - **Name tag:** `demo-vpc`
   - **IPv4 CIDR block:** *IPv4 CIDR manual input*
   - **IPv4 CIDR:** `10.0.0.0/16`
   - **IPv6 CIDR block:** *No IPv6 CIDR block*
   - **Tenancy:** *Default* (Dedicated tenancy is expensive)
   - **Tags (optional):** `Project = aws-networking-simplified`
6. Click **Create VPC**. You land on the VPC details page.
7. Enable DNS hostnames: select `demo-vpc`, click **Actions > Edit VPC settings**, tick **Enable DNS hostnames** (DNS resolution is already ON), then **Save**.

## Verify it works
- State shows **Available**.
- In the VPC details, find the **Main route table**, **Main network ACL** and a default **security group**. AWS created them for you.
- *DNS resolution* and *DNS hostnames* both show **Enabled**.

## Common mistakes and troubleshooting
- Choosing a very small CIDR (like `/24`) and running out of IPs later.
- Using a CIDR that **overlaps** with your office or another VPC. Peering and VPN then become impossible.
- Using the default VPC for production.
- Using the **VPC and more** wizard and accidentally creating a NAT Gateway (paid).

## Cleanup (do this when finished)
1. Select `demo-vpc` > **Actions > Delete VPC**. This also removes the attached default resources.

## Cost note
VPCs are free. You only pay for resources you create inside them (EC2, NAT Gateway, etc.).

## Interview questions
**Q: Can a VPC span multiple regions?**  
A: No. A VPC belongs to one region and spans all Availability Zones in it.

**Q: What CIDR sizes are allowed for a VPC?**  
A: From `/16` to `/28`.

---
[Next: Subnets](../02-subnets/README.md)
