# Subnets  
**🟢 Free (hands-on)**

> **In one line:** A smaller slice of your VPC that lives in one Availability Zone. Subnets are where your servers actually run.

## What is it?
A subnet is a smaller slice of your VPC's IP range that lives in exactly **one Availability Zone**. A *public* subnet has a route to the internet, a *private* subnet does not.

## Why does it exist?
Putting everything in one big flat network is risky and hard to control. Subnets let you **group resources by purpose** (web, app, database) and **spread them across data centres (AZs)**. Each group can then get different routing and firewall rules.

## When should you use it?
- You want to separate public-facing servers from private ones.
- You want high availability by placing resources in 2 or more AZs.
- You need different security or routing rules for different tiers.

## When should you NOT use it?
- There is no real 'when not'. Every VPC needs at least one subnet to place anything in it.
- Do not create too many tiny subnets. Plan your IP ranges first.

## Key benefits
- Security isolation between tiers.
- Fault tolerance through multiple AZs.
- Fine-grained routing control per subnet.
- Subnets are **free**.

## Key concepts
| Term | Meaning |
|---|---|
| **Public subnet** | A subnet whose route table has a route to an Internet Gateway. |
| **Private subnet** | A subnet with **no** route to an Internet Gateway. |
| **AZ binding** | One subnet = exactly one AZ. For multi-AZ you create one subnet per AZ. |
| **Reserved IPs** | AWS reserves 5 IPs per subnet: network address, VPC router, DNS, future use, broadcast. A `/24` gives 251 usable IPs. |
| **Auto-assign public IPv4** | A subnet setting. If ON, new instances get a public IP automatically (which is charged hourly). |

## Single AZ vs Multi-AZ
A subnet lives in **one** AZ, so for high availability you create the **same set of subnets in two AZs**. Subnets cost nothing, so a two-AZ layout is free to build.

| | Single AZ | Multi-AZ (used in this repo) |
|---|---|---|
| Subnets | 3 | 6 (3 per AZ) |
| If an AZ fails | App is down | App keeps running from the other AZ |
| Subnet cost | Free | Free |
| Best for | Quick labs | Production designs |

Read the full explanation in [docs/single-vs-multi-az.md](../docs/single-vs-multi-az.md).

## Real-world example
Web servers go in public subnets. Databases and app servers go in private subnets so the internet cannot reach them directly.

**Scenario:** An online store puts its web servers in public subnets, application servers in private subnets and its database in DB subnets, with a copy of each in a second AZ. Even if one data centre fails, the other AZ keeps the store running.

## Diagram
```mermaid
flowchart TB
  V["VPC 10.0.0.0/16"] --> A["Availability Zone A"]
  V --> B["Availability Zone B"]
  A --> PA["public-subnet-a 10.0.1.0/24"]
  A --> RA["private-subnet-a 10.0.2.0/24"]
  A --> DA["db-subnet-a 10.0.3.0/24"]
  B --> PB["public-subnet-b 10.0.11.0/24"]
  B --> RB["private-subnet-b 10.0.12.0/24"]
  B --> DB["db-subnet-b 10.0.13.0/24"]
```

## How it works
1. Each subnet gets a slice of the VPC CIDR.
2. AWS reserves 5 IPs in every subnet (network, router, DNS, future use, broadcast).
3. A subnet is *public* or *private* only because of its **route table** (next module), not because of its name.

## Hands-on steps (AWS Console)
**Before you start:** Module 01 completed (`demo-vpc` exists).

1. Open **VPC Console > Subnets > Create subnet**.
2. **VPC ID:** select `demo-vpc`.
3. Fill in the first subnet, then click **Add new subnet** for each of the others. You will create **six** subnets, three per AZ:
   - `public-subnet-a` | AZ `ap-south-1a` | CIDR `10.0.1.0/24`
   - `private-subnet-a` | AZ `ap-south-1a` | CIDR `10.0.2.0/24`
   - `db-subnet-a` | AZ `ap-south-1a` | CIDR `10.0.3.0/24`
   - `public-subnet-b` | AZ `ap-south-1b` | CIDR `10.0.11.0/24`
   - `private-subnet-b` | AZ `ap-south-1b` | CIDR `10.0.12.0/24`
   - `db-subnet-b` | AZ `ap-south-1b` | CIDR `10.0.13.0/24`
4. Click **Create subnet**.
5. Leave **Auto-assign public IPv4** turned **OFF**. You can enable it per instance at launch, which avoids accidental public IP charges.
6. (Optional) Prefer a single AZ for a very quick lab? Create only the `-a` subnets. Everything else in this repo still works.

## Verify it works
- All 6 subnets show **Available** with about **251** available IPs each.
- Three subnets show AZ `ap-south-1a` and three show `ap-south-1b`.
- No two CIDR ranges overlap, and all are inside `10.0.0.0/16`.

## Common mistakes and troubleshooting
- Thinking a subnet is public because of its name. It is public only because of its **route table**.
- Putting everything in a single AZ in production.
- Making subnets too small (`/28`) and running out of IPs.
- Choosing a subnet CIDR that overlaps another subnet or is outside the VPC range.

## Cleanup (do this when finished)
1. Select each subnet > **Actions > Delete subnet** (delete them before deleting the VPC).

## Cost note
Subnets are free.

## Interview questions
**Q: Can one subnet span two AZs?**  
A: No. A subnet is always inside one AZ.

**Q: How many IPs does AWS reserve in each subnet?**  
A: Five.

---
[Previous: VPC (Virtual Private Cloud)](../01-vpc/README.md) | [Next: Route Tables](../03-route-tables/README.md)
