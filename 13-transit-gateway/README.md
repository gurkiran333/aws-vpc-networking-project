# Transit Gateway  
**🔴 Paid (theory only)**

> **In one line:** A central cloud router: connect many VPCs and on-premises networks to one hub.

## What is it?
Transit Gateway (TGW) is a central cloud router. Many VPCs and on-premises networks connect to it, instead of creating many peering connections.

## Why does it exist?
With peering, N VPCs need up to N(N-1)/2 connections, and peering is not transitive. Transit Gateway (TGW) replaces this mesh with a hub-and-spoke design where every network connects once.

## When should you use it?
- 5+ VPCs or many AWS accounts.
- You need central control over who can talk to whom.
- You share one VPN or Direct Connect between many VPCs.

## When should you NOT use it?
- 2-3 VPCs: peering is simpler and cheaper.
- Very cost-sensitive setups with little traffic.

## Key benefits
- Simple hub-and-spoke architecture.
- Transitive routing between all attachments.
- Segmentation with multiple TGW route tables.
- Supports VPN, Direct Connect, inter-region peering and multi-account sharing.

## Key concepts
| Term | Meaning |
|---|---|
| **Attachment** | A connection from a VPC, VPN, Direct Connect gateway or another TGW. |
| **TGW route table** | Controls routing between attachments. |
| **Association / Propagation** | Association picks which table an attachment uses. Propagation advertises its routes into a table. |
| **Resource Access Manager (RAM)** | Used to share a TGW with other accounts. |
| **VPC route** | Each VPC route table still needs a route pointing to the TGW. |

## Real-world example
Companies with 5-100+ VPCs or accounts, where peering becomes too complicated.

**Scenario:** A company has 30 VPCs for different teams plus an office VPN. TGW connects them all. Separate TGW route tables keep `prod` and `dev` isolated while both can reach a shared-services VPC.

## Diagram
```mermaid
flowchart TB
  TGW["Transit Gateway"]
  V1["VPC A"] --- TGW
  V2["VPC B"] --- TGW
  V3["VPC C"] --- TGW
  VPN["Site-to-Site VPN"] --- TGW
  DX["Direct Connect"] --- TGW
```

## How it works
1. Create a TGW.
2. Attach VPCs (and VPNs) as **attachments**.
3. Route tables inside the TGW control who can talk to whom.
4. Add routes in each VPC route table pointing to the TGW.

## Hands-on steps
Not included on purpose, because this service costs money. The **How it works** section above lists the setup flow for reference.

## Common mistakes
- Forgetting routes in the VPC route tables.
- Overlapping CIDRs between attached VPCs.
- Putting everything in one TGW route table so prod and dev can talk.
- Using TGW for just two VPCs.

## Cheaper or free alternatives
- VPC peering (module 08), free to create.
- VPN or Direct Connect directly attached to a single VPC.

## Cost note
**Paid. Theory only.** Charged per attachment per hour plus per GB processed. See the [Transit Gateway pricing page](https://aws.amazon.com/transit-gateway/pricing/).

TGW charges per attachment per hour plus per GB processed. Many attachments can add up to hundreds of dollars a month.

## Interview questions
**Q: Peering vs Transit Gateway?**  
A: Peering is simple, point-to-point, non-transitive. TGW is a hub that scales to many networks and is transitive.

**Q: How do you isolate prod from dev on TGW?**  
A: Use separate TGW route tables and control association and propagation.

---
[Previous: Interface Endpoints and AWS PrivateLink](../12-interface-endpoints-privatelink/README.md) | [Next: Site-to-Site VPN](../14-site-to-site-vpn/README.md)
