# Site-to-Site VPN  
**🔴 Paid (theory only)**

> **In one line:** An encrypted tunnel over the internet between your office or data centre and your VPC.

## What is it?
An encrypted IPsec tunnel over the internet between your office or data centre and your VPC.

## Why does it exist?
Companies often have servers on-premises that must talk to AWS privately. A VPN gives secure, encrypted connectivity in hours, without waiting for a dedicated line.

## When should you use it?
- Connecting an office or data centre to AWS quickly.
- Backup path for Direct Connect.
- Moderate bandwidth needs.

## When should you NOT use it?
- Very high or consistent bandwidth or low latency: use Direct Connect.
- Individual remote users: use Client VPN.

## Key benefits
- Quick to set up.
- Encrypted with IPsec.
- Two tunnels for redundancy.
- Much cheaper than a dedicated line.

## Key concepts
| Term | Meaning |
|---|---|
| **Customer Gateway (CGW)** | Represents your on-premises router or firewall. |
| **Virtual Private Gateway (VGW)** | The AWS side of the VPN, attached to one VPC. |
| **Two tunnels** | Each VPN connection has two tunnels in different AZs for resilience. |
| **Static vs dynamic (BGP)** | Static: you list the routes. BGP: routes are exchanged automatically. |
| **Route propagation** | Lets the route table learn on-premises routes automatically. |

## Real-world example
A company connects its office network to AWS to access private servers.

**Scenario:** A company's head office router builds IPsec tunnels to AWS. Staff in the office can reach a private database in the VPC by its private IP.

## Diagram
```mermaid
flowchart LR
  O["Office / Data Centre<br/>Customer Gateway"] <-->|"2 IPsec tunnels"| VGW["Virtual Private Gateway<br/>or Transit Gateway"]
  VGW <--> V["VPC"]
```

## How it works
1. Create a **Customer Gateway** (your office router's public IP).
2. Create a **Virtual Private Gateway** and attach it to the VPC.
3. Create the VPN connection. AWS gives two tunnels for redundancy.
4. Configure your router and enable route propagation.

## Hands-on steps
Not included on purpose, because this service costs money. The **How it works** section above lists the setup flow for reference.

## Common mistakes
- Configuring only one tunnel.
- Overlapping CIDRs between the office and the VPC.
- Forgetting to enable route propagation.
- Security groups or NACLs blocking on-premises traffic.

## Cheaper or free alternatives
- Direct Connect (module 16) for large, stable bandwidth.
- Client VPN (module 15) for individual users.
- AWS Systems Manager Session Manager for admin access without VPN.

## Cost note
**Paid. Theory only.** Charged per VPN connection per hour plus data transfer. See the [VPN pricing page](https://aws.amazon.com/vpn/pricing/).

Charged per VPN connection per hour plus data transfer out. Check the VPN pricing page for your region.

## Interview questions
**Q: How many tunnels does a Site-to-Site VPN have?**  
A: Two, for redundancy.

**Q: VPN vs Direct Connect?**  
A: VPN is quick, encrypted, over the internet. Direct Connect is a private dedicated line with consistent performance.

---
[Previous: Transit Gateway](../13-transit-gateway/README.md) | [Next: AWS Client VPN](../15-client-vpn/README.md)
