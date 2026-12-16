# Interface Endpoints and AWS PrivateLink  
**🔴 Paid (theory only)**

> **In one line:** A private network interface in your subnet that connects you to AWS services or partner services without using the internet.

## What is it?
An interface endpoint puts a private network interface (ENI) with a private IP in your subnet so you can reach **AWS services or other companies' services** without using the internet. This technology is called PrivateLink.

## Why does it exist?
Many AWS services (SSM, ECR, Secrets Manager, KMS...) are reached over public endpoints by default. With PrivateLink the traffic stays inside the AWS network, which helps security and compliance, and lets private subnets work without internet access.

## When should you use it?
- Private subnets must reach AWS services without NAT or internet.
- Compliance requires traffic to stay off the public internet.
- You consume (or publish) a SaaS service privately, including across accounts or overlapping CIDRs.

## When should you NOT use it?
- S3 or DynamoDB from inside the VPC: use the free **gateway endpoint**.
- Low-traffic labs: hourly charges per endpoint per AZ add up.

## Key benefits
- No IGW, NAT or public IP needed.
- Private IP inside your subnet, controlled by security groups.
- Works across accounts and with overlapping CIDRs.
- Endpoint policies add fine-grained control.

## Key concepts
| Term | Meaning |
|---|---|
| **Interface endpoint** | An ENI with a private IP in your subnet that represents a service. |
| **Private DNS** | Makes the normal service hostname resolve to the endpoint's private IP. |
| **Endpoint service** | How you publish **your own** service through PrivateLink (behind a Network Load Balancer). |
| **Security group** | Attached to the endpoint. Must allow HTTPS (443) from your clients. |
| **Per-AZ** | Create the endpoint in each AZ you use. |

## Real-world example
Private access to services like SSM, ECR, Secrets Manager, or to a SaaS vendor's service.

**Scenario:** A bank runs servers in private subnets with no internet access at all. Interface endpoints for Systems Manager and Secrets Manager let admins and apps use those services privately.

## Diagram
```mermaid
flowchart LR
  E["EC2 (private subnet)"] --> ENI["Interface Endpoint ENI<br/>10.0.2.x"]
  ENI --> PL["AWS PrivateLink"] --> S["AWS service or partner service"]
```

## How it works
1. You create an endpoint for a service in selected subnets.
2. AWS creates an ENI in each subnet with a private IP.
3. A private DNS name points the service address to that ENI.
4. A security group on the endpoint controls who can use it.

## Hands-on steps
Not included on purpose, because this service costs money. The **How it works** section above lists the setup flow for reference.

## Common mistakes
- Private DNS not enabled, so the app still uses the public address.
- Endpoint security group does not allow 443.
- Using it for S3 when the free gateway endpoint is enough.
- Forgetting that some services need several endpoints (SSM needs more than one).

## Cheaper or free alternatives
- Gateway endpoint for S3 / DynamoDB (free).
- NAT Gateway (also paid, but covers any internet destination).

## Cost note
**Paid. Theory only.** Charged per endpoint per AZ per hour plus per GB of data. Check the [PrivateLink pricing page](https://aws.amazon.com/privatelink/pricing/).

Interface endpoints are billed per endpoint per AZ per hour plus per GB. Several endpoints in several AZs can cost more than you expect.

## Interview questions
**Q: Gateway vs interface endpoint?**  
A: Gateway is free and S3/DynamoDB only. Interface supports many services, uses an ENI, and is paid.

**Q: What is AWS PrivateLink?**  
A: The technology behind interface endpoints and endpoint services for private connectivity.

---
[Previous: NAT Gateway](../11-nat-gateway/README.md) | [Next: Transit Gateway](../13-transit-gateway/README.md)
