# NAT Gateway  
**🔴 Paid (theory only)**

> **In one line:** Lets private servers reach the internet (for updates and APIs) without letting the internet reach them.

## What is it?
A NAT Gateway lets instances in a **private subnet** start connections to the internet (for updates, APIs) while staying unreachable from the internet.

## Why does it exist?
Private servers should not have public IPs, but they still need to download patches or call external APIs. A NAT Gateway sits in a public subnet and makes outbound requests on their behalf, hiding the private IPs.

## When should you use it?
- Private app servers that call third-party APIs.
- OS or package updates from private subnets.
- Containers pulling images from public registries.

## When should you NOT use it?
- Only S3 or DynamoDB is needed: use a **gateway endpoint** (free).
- Only IPv6 is needed: use an **egress-only IGW** (free).
- Small labs: the hourly and data charges add up fast.

## Key benefits
- Fully managed, scales automatically, no patching.
- Highly available inside its AZ.
- Private IPs stay hidden.
- Simple to set up.

## Key concepts
| Term | Meaning |
|---|---|
| **Public NAT Gateway** | Sits in a public subnet with an Elastic IP and sends traffic to the internet via the IGW. |
| **Private NAT Gateway** | Used for traffic between private networks (for example overlapping CIDRs). No internet. |
| **Per-AZ design** | A NAT Gateway lives in one AZ. Production uses one per AZ. |
| **Elastic IP** | A fixed public IPv4 required by a public NAT Gateway. |
| **Outbound only** | The internet cannot start connections to the instances behind it. |

## Real-world example
Private app servers that need `yum update` or call external APIs.

**Scenario:** Private application servers install security patches every night. They send requests through the NAT Gateway in the public subnet, which uses its Elastic IP to talk to the update servers.

## Diagram
```mermaid
flowchart LR
  P["Private EC2"] --> PR["private-rt<br/>0.0.0.0/0 to NAT"]
  PR --> N["NAT Gateway<br/>(in public subnet, Elastic IP)"]
  N --> IGW["Internet Gateway"] --> I["Internet"]
```

## How it works
1. The NAT Gateway is created in a **public** subnet and gets an Elastic IP.
2. The private route table sends `0.0.0.0/0` to the NAT Gateway.
3. The NAT Gateway forwards the traffic through the IGW and returns replies to the instance.
4. For high availability, create one NAT Gateway per AZ.

## Hands-on steps
Not included on purpose, because this service costs money. The **How it works** section above lists the setup flow for reference.

## Common mistakes
- Creating it in a **private** subnet (it must be in a public subnet).
- Forgetting the route `0.0.0.0/0 -> NAT` in the private route table.
- Using one NAT Gateway for several AZs (cross-AZ charges and single point of failure).
- Leaving it running after a lab.
- Sending S3 traffic through NAT instead of a free gateway endpoint.

## Cheaper or free alternatives
- S3 / DynamoDB gateway endpoint (module 07), free.
- Egress-only IGW for IPv6 (module 10), free.
- A self-managed NAT instance (cheaper, but you patch and scale it).
- Interface endpoints for specific AWS services (module 12).

## Cost note
**Paid. Not created in this repo.** You pay per hour the gateway exists **plus** per GB processed, and also for its Elastic IP. This is the most common surprise bill for beginners. Free alternatives: S3 gateway endpoint (module 07) or an egress-only IGW for IPv6 (module 10). See the [AWS VPC pricing page](https://aws.amazon.com/vpc/pricing/).

As an illustration only: in many regions one NAT Gateway costs roughly USD 30+ per month just for existing, plus a per-GB processing fee. Prices differ by region, so always check the pricing page.

## Interview questions
**Q: Where do you place a NAT Gateway?**  
A: In a public subnet, with an Elastic IP.

**Q: How do you make NAT highly available?**  
A: Create one NAT Gateway per AZ and route each private subnet to the one in its own AZ.

---
[Previous: IPv6 and Egress-Only Internet Gateway](../10-ipv6-and-egress-only-igw/README.md) | [Next: Interface Endpoints and AWS PrivateLink](../12-interface-endpoints-privatelink/README.md)
