# VPC Peering  
**🟢 Free (hands-on)**

> **In one line:** A private link between two VPCs so they can talk using private IP addresses.

## What is it?
VPC peering is a private connection between **two VPCs** so they can talk using private IPs. Their CIDR blocks must **not overlap**.

## Why does it exist?
Sometimes workloads live in different VPCs (different teams, environments or accounts) but must talk to each other. Peering connects them privately without going over the internet, a VPN or a gateway.

## When should you use it?
- Connecting 2 or 3 VPCs (app VPC and shared-services VPC, for example).
- Connecting VPCs of different AWS accounts or different regions.
- You want low latency and no extra hourly cost.

## When should you NOT use it?
- Many VPCs (roughly 5 or more). The number of connections explodes. Use Transit Gateway.
- VPCs with **overlapping CIDRs**. Peering cannot be created.
- You need transitive routing (A to C through B). Peering does not support it.

## Key benefits
- Private traffic, no internet.
- Low latency, no bandwidth bottleneck, no single point of failure.
- Works across accounts and regions.
- No hourly charge for the connection.

## Key concepts
| Term | Meaning |
|---|---|
| **Requester / Accepter** | One VPC asks, the other accepts. |
| **Non-overlapping CIDRs** | Both VPCs must use different IP ranges. |
| **Not transitive** | A-B and B-C does **not** mean A-C. |
| **Routes on both sides** | Each VPC needs a route to the other VPC's CIDR via the peering connection. |
| **Security groups** | Still apply. Allow the other VPC's CIDR (or reference its security group in the same region). |

## Real-world example
Connecting a shared-services VPC to an app VPC, or the dev account to the test account.

**Scenario:** A company has an `app-vpc` and a `shared-tools-vpc` (monitoring, CI). Peering lets the app servers send metrics to the tools VPC privately.

## Diagram
```mermaid
flowchart LR
  A["VPC A 10.0.0.0/16"] <-->|"Peering pcx-xxxx"| B["VPC B 10.1.0.0/16"]
  A -.- RA["Route: 10.1.0.0/16 to pcx"]
  B -.- RB["Route: 10.0.0.0/16 to pcx"]
```

## How it works
1. One VPC sends a peering **request**, the other **accepts**.
2. Both sides add a route to the other VPC's CIDR via the peering connection.
3. Security groups must allow the traffic.
4. Peering is **not transitive**: A-B and B-C does not mean A-C.

## Hands-on steps (AWS Console)
**Before you start:** Modules 01 to 03 completed.

1. **Create the second VPC:** VPC Console > Your VPCs > Create VPC > **VPC only**, name `peer-vpc`, CIDR `10.1.0.0/16`.
2. **Request peering:** open **Peering connections > Create peering connection**.
   - Name: `demo-to-peer`
   - Requester VPC: `demo-vpc`
   - Account: **My account**, Region: **This Region**
   - Accepter VPC: `peer-vpc`
   - Click **Create peering connection** (status: *Pending acceptance*)
3. **Accept:** select the connection, click **Actions > Accept request**, confirm. Status becomes **Active**.
4. **Route in demo-vpc:** Route tables > `private-rt` > Edit routes > Add route:
   - Destination `10.1.0.0/16`, Target **Peering Connection** > `demo-to-peer`
   - Save changes
5. **Route in peer-vpc:** Route tables > the main route table of `peer-vpc` > Edit routes > Add route:
   - Destination `10.0.0.0/16`, Target **Peering Connection** > `demo-to-peer`
   - Save changes
6. When you later launch instances, allow the other VPC's CIDR in their security groups.

## Verify it works
- Peering connection status is **Active**.
- Both route tables show the new route with status **Active**.
- The two VPC CIDRs do not overlap.

## Common mistakes and troubleshooting
- Overlapping CIDRs.
- Adding the route in only one VPC.
- Forgetting to **accept** the request (stays *Pending acceptance*).
- Security groups not allowing the traffic.
- Expecting traffic to flow through a middle VPC.

## Cleanup (do this when finished)
1. Delete the added routes.
2. **Actions > Delete peering connection**.
3. Delete `peer-vpc`.

## Cost note
Creating a peering connection is free. Data transferred between different Availability Zones or regions is charged, so do not move large data during tests.

## Interview questions
**Q: Is VPC peering transitive?**  
A: No.

**Q: When would you pick Transit Gateway over peering?**  
A: When you connect many VPCs or need central routing.

---
[Previous: Gateway VPC Endpoints (S3 and DynamoDB)](../07-vpc-endpoints-gateway/README.md) | [Next: DHCP Option Sets and DNS Settings](../09-dhcp-options/README.md)
