# IPv6 and Egress-Only Internet Gateway  
**🟢 Free (hands-on)**

> **In one line:** Use IPv6 addresses in your VPC, and a free gateway that lets private resources go out but blocks all inbound connections.

## What is it?
VPCs can also use IPv6. IPv6 addresses are all public, so AWS provides the **Egress-Only Internet Gateway**: it lets private instances go **out** to the internet but blocks anything coming **in**.

## Why does it exist?
IPv4 addresses are running out and AWS now charges for public IPv4 addresses. IPv6 addresses are plentiful and free. But all IPv6 addresses are public, so to keep a server private you need the **egress-only Internet Gateway**: outbound allowed, inbound blocked.

## When should you use it?
- Large-scale apps that need many addresses.
- You want to reduce public IPv4 and NAT Gateway costs.
- Your private servers only need outbound access to IPv6 services.

## When should you NOT use it?
- Your application or a dependency does not support IPv6.
- You need outbound IPv4 access from private subnets (that still needs NAT).

## Key benefits
- Free IPv6 addresses and free egress-only gateway.
- Huge address space.
- Private servers can reach the internet without a paid NAT Gateway.
- Simple outbound-only security.

## Key concepts
| Term | Meaning |
|---|---|
| **Dual stack** | Resources have both IPv4 and IPv6 addresses. |
| **VPC / subnet IPv6 size** | AWS gives the VPC a `/56` and each subnet a `/64`. |
| **`::/0`** | The IPv6 equivalent of `0.0.0.0/0` (all addresses). |
| **All IPv6 is public** | There is no private IPv6 NAT, so use an egress-only IGW to block inbound. |
| **Egress-only IGW** | Stateful: replies to outbound connections are allowed, new inbound connections are not. |

## Real-world example
IPv6 is used for large-scale apps and to avoid IPv4 address costs. The egress-only gateway is the IPv6 version of a NAT Gateway, but it is free.

**Scenario:** A private subnet of worker servers downloads updates from IPv6-enabled repositories through the egress-only gateway. No NAT Gateway, no public IPv4 charge, and nobody can start a connection to the workers.

## Diagram
```mermaid
flowchart LR
  P["Private EC2 (IPv6)"] --> RT["private-rt<br/>::/0 to egress-only IGW"]
  RT --> EI["Egress-Only IGW"]
  EI --> I["Internet"]
  I -. "inbound blocked" .-> EI
```

## How it works
1. Add an Amazon-provided IPv6 CIDR to the VPC and to the subnets.
2. Create an egress-only IGW and attach it to the VPC.
3. Route `::/0` to the egress-only IGW in the private route table.
4. Instances can start outgoing connections, but outsiders cannot start one.

## Hands-on steps (AWS Console)
**Before you start:** Modules 01 to 03 completed.

1. **Add IPv6 to the VPC:** Your VPCs > select `demo-vpc` > **Actions > Edit CIDRs** > **Add new IPv6 CIDR** > *Amazon-provided IPv6 CIDR block* > **Select CIDR** > **Close**.
2. **Add IPv6 to a subnet:** Subnets > `private-subnet-a` > **Actions > Edit IPv6 CIDRs** > **Add IPv6 CIDR** > keep the suggested value (ending in `00::/64`) > **Save**.
3. **Create the egress-only gateway:** Egress-only internet gateways > **Create**.
   - Name: `demo-eigw`
   - VPC: `demo-vpc`
   - Click **Create**
4. **Add the route:** Route tables > `private-rt` > **Routes > Edit routes > Add route**.
   - Destination: `::/0`
   - Target: **Egress Only Internet Gateway** > `demo-eigw`
   - Save changes

## Verify it works
- `private-rt` shows `::/0 -> eigw-xxxx` with status **Active**.
- `private-subnet-a` shows an IPv6 CIDR.
- `public-rt` is unchanged.

## Common mistakes and troubleshooting
- Forgetting the `::/0` route.
- Security groups and NACLs without IPv6 rules.
- Assuming IPv6 addresses are private.
- Expecting the egress-only gateway to handle IPv4 traffic (it does not).

## Cleanup (do this when finished)
1. Delete the `::/0` route.
2. Delete the egress-only IGW.
3. Remove the IPv6 CIDR from the subnet and the VPC (or just delete the VPC).

## Cost note
IPv6 CIDRs and the egress-only IGW are free. Data transfer charges still apply as usual.

## Interview questions
**Q: IPv6 equivalent of a NAT Gateway?**  
A: The egress-only Internet Gateway.

**Q: Are IPv6 addresses private in AWS?**  
A: No, they are globally unique and public.

---
[Previous: DHCP Option Sets and DNS Settings](../09-dhcp-options/README.md) | [Next: NAT Gateway](../11-nat-gateway/README.md)
