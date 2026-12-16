# AWS Networking Simplified

A beginner-friendly guide to **AWS networking**. Every service has a simple diagram, a short workflow, and (for free services) copy-paste Console steps with cleanup.

The project is **cost-aware**: hands-on labs use only free networking features. Paid services are explained with diagrams and documentation only.

## Who is this for?
- Students and freshers learning AWS networking
- Recruiters and reviewers who want a quick look at my cloud fundamentals
- Anyone who wants to learn without getting a surprise bill

## Cost legend
| Icon | Meaning |
|---|---|
| 🟢 Free | Hands-on steps included. The networking feature itself has no charge. |
| 🔴 Paid | Theory, diagram and pricing note only. Nothing is created. |

> Read [docs/cost-safety.md](docs/cost-safety.md) **before** you start any lab.
> New to high availability? See [Single AZ vs Multi-AZ](docs/single-vs-multi-az.md).

## Big picture
```mermaid
flowchart LR
  U["Internet"] --> IGW["Internet Gateway"]
  IGW --> PUB["Public Subnet<br/>Web server"]
  PUB --> PRI["Private Subnet<br/>App server"]
  PRI --> DB["DB Subnet<br/>Database"]
  PRI --> EP["S3 Gateway Endpoint"] --> S3["Amazon S3"]
```

## Modules
| # | Service | Type |
|---|---|---|
| 01 | [VPC (Virtual Private Cloud)](01-vpc/README.md) | 🟢 Hands-on |
| 02 | [Subnets](02-subnets/README.md) | 🟢 Hands-on |
| 03 | [Route Tables](03-route-tables/README.md) | 🟢 Hands-on |
| 04 | [Internet Gateway (IGW)](04-internet-gateway/README.md) | 🟢 Hands-on |
| 05 | [Security Groups](05-security-groups/README.md) | 🟢 Hands-on |
| 06 | [Network ACL (NACL)](06-network-acl/README.md) | 🟢 Hands-on |
| 07 | [Gateway VPC Endpoints (S3 and DynamoDB)](07-vpc-endpoints-gateway/README.md) | 🟢 Hands-on |
| 08 | [VPC Peering](08-vpc-peering/README.md) | 🟢 Hands-on |
| 09 | [DHCP Option Sets and DNS Settings](09-dhcp-options/README.md) | 🟢 Hands-on |
| 10 | [IPv6 and Egress-Only Internet Gateway](10-ipv6-and-egress-only-igw/README.md) | 🟢 Hands-on |
| 11 | [NAT Gateway](11-nat-gateway/README.md) | 🔴 Theory only |
| 12 | [Interface Endpoints and AWS PrivateLink](12-interface-endpoints-privatelink/README.md) | 🔴 Theory only |
| 13 | [Transit Gateway](13-transit-gateway/README.md) | 🔴 Theory only |
| 14 | [Site-to-Site VPN](14-site-to-site-vpn/README.md) | 🔴 Theory only |
| 15 | [AWS Client VPN](15-client-vpn/README.md) | 🔴 Theory only |
| 16 | [AWS Direct Connect](16-direct-connect/README.md) | 🔴 Theory only |
| 17 | [AWS Network Firewall](17-network-firewall/README.md) | 🔴 Theory only |
| 18 | [AWS Global Accelerator](18-global-accelerator/README.md) | 🔴 Theory only |
| 19 | [Elastic Load Balancing (ALB, NLB, GWLB)](19-elastic-load-balancing/README.md) | 🔴 Theory only |
| 20 | [Amazon Route 53 (DNS)](20-route-53/README.md) | 🔴 Theory only |
| 21 | [VPC Flow Logs](21-vpc-flow-logs/README.md) | 🔴 Theory only |
| 22 | [Amazon CloudFront (CDN)](22-cloudfront/README.md) | 🔴 Theory only |

## Final project
[Three-tier, Multi-AZ VPC](projects/three-tier-vpc/README.md): combines VPC, subnets in two AZs, route tables, IGW, security groups, NACL and an S3 gateway endpoint into one real-world design.

## Bonus: Infrastructure as Code
[CloudFormation and Terraform](bonus-iac/README.md): create and delete the final project with one command.

## Suggested learning path
1. **Basics:** 01 VPC, 02 Subnets, 03 Route Tables
2. **Internet access:** 04 Internet Gateway
3. **Security:** 05 Security Groups, 06 Network ACL
4. **Private connectivity:** 07 Gateway Endpoints, 08 VPC Peering
5. **Extras:** 09 DHCP and DNS, 10 IPv6
6. **Theory:** 11 to 22 (paid services, read only)
7. **Build:** the final project
8. **Automate:** the bonus IaC folder

## How each module is structured
In-one-line summary, What is it, Why it exists, When to use, When NOT to use, Key benefits, Key concepts, Real-world example, Diagram, How it works, **Hands-on steps** (🟢 modules), Verify, Common mistakes, Cleanup, Cost note, Interview questions.

> **Looking for the create steps?** Open any 🟢 module folder (for example [01-vpc](01-vpc/README.md)) and go to the **Hands-on steps** section.

## Disclaimer
AWS pricing and free-tier rules change and differ by account. Always check the official [AWS pricing pages](https://aws.amazon.com/pricing/) and your Billing dashboard. Follow the cleanup steps after every lab.

## License
MIT
