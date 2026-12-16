# Internet Gateway (IGW)  
**🟢 Free (hands-on)**

> **In one line:** The door between your VPC and the internet. Without it, nothing in your VPC can be reached from outside.

## What is it?
An Internet Gateway connects your VPC to the internet. It is horizontally scaled and highly available, and you do not manage it.

## Why does it exist?
A new VPC is completely closed. The Internet Gateway (IGW) opens a path in both directions. It also translates between the instance's private IP and its public IP (one-to-one NAT), so the internet can reach it.

## When should you use it?
- Public websites, APIs and load balancers.
- A bastion/jump host that you SSH into.
- Any resource that needs a public IPv4 or IPv6 address.

## When should you NOT use it?
- Databases and internal services. Keep them private.
- Private servers that only need **outbound** access: use a NAT Gateway (paid) or an endpoint instead.

## Key benefits
- Managed by AWS, highly available, scales automatically.
- No bandwidth limit for you to manage.
- The IGW itself is **free**.

## Key concepts
| Term | Meaning |
|---|---|
| **Attachment** | An IGW must be attached to a VPC. One VPC can have only **one** IGW. |
| **Route requirement** | Attaching is not enough. You also need `0.0.0.0/0 -> IGW` in the route table. |
| **Public IP requirement** | The instance needs a public IPv4 (or Elastic IP) or an IPv6 address. |
| **Two-way traffic** | Unlike an egress-only IGW or NAT, the IGW allows connections started from the internet. |

## Real-world example
Any public website or API on AWS uses an IGW so that users can reach the server.

**Scenario:** A blog server in `public-subnet-a` gets a public IP. Visitors hit that IP, the request passes through the IGW, then `public-rt`, and reaches the server. The reply returns the same way.

## Diagram
```mermaid
flowchart LR
  U["User on Internet"] <--> IGW["Internet Gateway"]
  IGW <--> RT["public-rt<br/>0.0.0.0/0 to IGW"]
  RT <--> S["Public Subnet"]
  S <--> E["EC2 with public IP"]
```

## How it works
1. Create an IGW and attach it to the VPC.
2. Add the route `0.0.0.0/0 -> IGW` to the public route table.
3. The instance needs a public IPv4 address (or Elastic IP).
4. Security group and NACL must allow the traffic.

## Hands-on steps (AWS Console)
**Before you start:** Modules 01 to 03 completed.

1. Open **VPC Console > Internet gateways > Create internet gateway**.
2. Name tag: `demo-igw`. Click **Create internet gateway**.
3. On the next page click **Actions > Attach to VPC**, select `demo-vpc`, click **Attach internet gateway**. State becomes **Attached**.
4. Go to **Route tables**, select `public-rt`, open the **Routes** tab, click **Edit routes**.
5. Click **Add route**:
   - Destination: `0.0.0.0/0`
   - Target: **Internet Gateway** > select `demo-igw`
6. Click **Save changes**.

## Verify it works
- IGW state is **Attached** to `demo-vpc`.
- `public-rt` shows `0.0.0.0/0 -> igw-xxxx` with status **Active**.
- `private-rt` has **no** IGW route.

## Common mistakes and troubleshooting
- Creating the IGW but forgetting to **attach** it.
- Forgetting the `0.0.0.0/0` route.
- Instance has no public IP.
- Security group or NACL blocks the traffic.
- Confusing IGW with NAT Gateway.

## Cleanup (do this when finished)
1. Delete the `0.0.0.0/0` route from `public-rt`.
2. **Actions > Detach from VPC**.
3. **Actions > Delete internet gateway**.

## Cost note
The IGW itself is free. Since 2024 AWS charges per hour for every **public IPv4 address**, so keep test instances short-lived.

## Interview questions
**Q: Difference between an Internet Gateway and a NAT Gateway?**  
A: IGW allows two-way internet access for resources with public IPs. NAT Gateway allows only outbound access for private resources.

**Q: How many IGWs can a VPC have?**  
A: One.

---
[Previous: Route Tables](../03-route-tables/README.md) | [Next: Security Groups](../05-security-groups/README.md)
